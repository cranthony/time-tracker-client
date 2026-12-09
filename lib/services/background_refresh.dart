import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/note.dart';
import '../models/proposal.dart';
import '../models/schedule_hints.dart';
import '../outbox/background_sync.dart';
import '../models/trait.dart' show traitStatuses;
import 'actions_repository.dart';
import 'app_settings.dart';
import 'event_store.dart';
import 'goals_repository.dart';
import 'habits_repository.dart';
import 'circadian_repository.dart';
import 'mcp_client.dart';
import 'notes_repository.dart';
import 'people_repository.dart';
import 'proposal_repository.dart';
import 'schedule_hints_repository.dart';
import 'traits_repository.dart';
import 'weather.dart';

/// How long after a routine's time the app fetches, unless it's changed
/// ([AppSettings.refreshDelay]): it takes a while to run.
const refreshDelay = AppSettings.defaultRefreshDelay;

/// How long the app goes without fetching, when no routine's time comes
/// sooner.
const refreshFallback = Duration(hours: 6);

/// How often the app fetches again while a compaction's proposal is
/// expected and hasn't come, unless it's changed
/// ([AppSettings.retryInterval]).
const retryInterval = AppSettings.defaultRetryInterval;

/// How long after a compaction's time the app keeps fetching again for
/// its proposal: then it waits for the next.
const retryWindow = Duration(hours: 3);

/// A routine expected to make a proposal (see
/// [AppSettings.expectsProposal]) whose proposal hasn't come: the
/// routine, and when it ran.
typedef AwaitedProposal = ({ScheduleHint hint, DateTime at});

/// When the next background fetch is due, and why: [hint]'s time, plus
/// the delay -- or, a [retry], [hint]'s proposal not yet come, sooner --
/// or, with no hint, the fallback, [refreshFallback] from now.
typedef RefreshPlan = ({DateTime at, ScheduleHint? hint, bool retry});

/// The next fetch after [now]: [delay] after the next of [hints]' times
/// (each daily, in the phone's local time), unless the [fallback] from
/// now comes first -- or, [awaiting] a proposal, [retry] from now, until
/// [retryWindow] after its routine ran.
RefreshPlan nextRefresh(
  DateTime now,
  List<ScheduleHint> hints, {
  Duration delay = refreshDelay,
  Duration fallback = refreshFallback,
  Duration? retry = retryInterval,
  AwaitedProposal? awaiting,
}) {
  RefreshPlan plan = (at: now.add(fallback), hint: null, retry: false);
  for (final hint in hints) {
    var at = DateTime(
      now.year,
      now.month,
      now.day,
      hint.hour,
      hint.minute,
    ).add(delay);
    if (!at.isAfter(now)) {
      at = DateTime(
        now.year,
        now.month,
        now.day + 1,
        hint.hour,
        hint.minute,
      ).add(delay);
    }
    if (at.isBefore(plan.at)) plan = (at: at, hint: hint, retry: false);
  }
  if (awaiting != null && retry != null) {
    final at = now.add(retry);
    if (at.isBefore(awaiting.at.add(retryWindow)) && at.isBefore(plan.at)) {
      plan = (at: at, hint: awaiting.hint, retry: true);
    }
  }
  return plan;
}

/// The latest of [hints] that [expects] a proposal and ran in the
/// [retryWindow] before [now] -- today, or yesterday -- or null.
AwaitedProposal? expectedProposal(
  DateTime now,
  List<ScheduleHint> hints,
  bool Function(ScheduleHint hint) expects,
) {
  AwaitedProposal? latest;
  for (final hint in hints) {
    if (!expects(hint)) continue;
    for (final day in [now.day, now.day - 1]) {
      final at = DateTime(now.year, now.month, day, hint.hour, hint.minute);
      if (at.isAfter(now) || !now.isBefore(at.add(retryWindow))) continue;
      if (latest == null || at.isAfter(latest.at)) {
        latest = (hint: hint, at: at);
      }
    }
  }
  return latest;
}

/// What the last background fetch did: when, what it fetched and what it
/// couldn't, and whether it found the user signed out; and the routine
/// whose proposal it expected and didn't find ([awaiting]).
class RefreshRecord {
  const RefreshRecord({
    required this.at,
    this.fetched = const [],
    this.failed = const [],
    this.signedOut = false,
    this.awaiting,
  });

  final DateTime at;
  final List<String> fetched;
  final List<String> failed;
  final bool signedOut;
  final AwaitedProposal? awaiting;

  bool get ok => failed.isEmpty && !signedOut;

  static const _key = 'background_refresh_last';

  /// The last one, as kept on the device; null if there's been none.
  static Future<RefreshRecord?> load() async {
    try {
      final json = await SharedPreferencesAsync().getString(_key);
      if (json == null) return null;
      final map = jsonDecode(json) as Map;
      DateTime time(Object? t) => DateTime.parse(t as String).toLocal();
      return RefreshRecord(
        at: time(map['at']),
        fetched: [for (final f in map['fetched'] as List? ?? []) '$f'],
        failed: [for (final f in map['failed'] as List? ?? []) '$f'],
        signedOut: map['signed_out'] == true,
        awaiting: switch (map['awaiting']) {
          {'at': final String at, 'hint': final Object hint} =>
            switch (ScheduleHint.fromJson(hint)) {
              final hint? => (hint: hint, at: time(at)),
              null => null,
            },
          _ => null,
        },
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save() async {
    String time(DateTime t) => t.toUtc().toIso8601String();
    try {
      await SharedPreferencesAsync().setString(
        _key,
        jsonEncode({
          'at': time(at),
          'fetched': fetched,
          'failed': failed,
          if (signedOut) 'signed_out': true,
          if (awaiting case final a?)
            'awaiting': {'at': time(a.at), 'hint': a.hint.toJson()},
        }),
      );
    } catch (_) {
      // Not said, then.
    }
  }
}

/// What a background fetch reads, each into what the app keeps from run
/// to run, for it to show at once when it opens: the routines' times
/// (to plan the next), the notes not yet compacted and when notes were
/// last compacted, the open proposal, every action, trait (and the
/// traits' scoring defaults), person, location, habit and goal, the
/// circadian rhythm, and the week either side of today's events. Each
/// is fetched on its own, best effort; signed out, it stops. [clock]
/// says when it ran.
///
/// After a routine that [expects] a proposal, it says if the proposal
/// hasn't come ([RefreshRecord.awaiting]), for the next fetch to come
/// sooner: none is open through a time after the routine ran -- as
/// Claude's own revision runs, not as the user extended it -- and no
/// compaction was confirmed since.
Future<RefreshRecord> refreshCaches({
  ScheduleHintsRepository? hints,
  NotesRepository? notes,
  ProposalRepository? proposals,
  ActionsRepository? actions,
  TraitsRepository? traits,
  PeopleRepository? people,
  HabitsRepository? habits,
  GoalsRepository? goals,
  CircadianRepository? circadian,
  EventStore? events,
  bool Function(ScheduleHint hint)? expects,
  DateTime Function() clock = DateTime.now,
}) async {
  final fetched = <String>[], failed = <String>[];
  final started = clock();
  ScheduleHints? times;
  CompactionStatus? status;
  var proposalFetched = false;
  Proposal? proposal;
  final steps = <(String, Future<void> Function()?)>[
    (
      'routine times',
      hints == null ? null : () async => times = await hints.hints(),
    ),
    (
      'notes',
      notes == null
          ? null
          : () async {
              await notes.uncompactedNotes();
              status = await notes.compactionStatus();
            },
    ),
    (
      'proposal',
      proposals == null
          ? null
          : () async {
              proposal = await proposals.current();
              proposalFetched = true;
            },
    ),
    ('actions', actions == null ? null : () => actions.actions()),
    (
      'traits',
      traits == null
          ? null
          : () async {
              await traits.traits(statuses: [...traitStatuses.keys]);
              await traits.scoringDefaults();
            },
    ),
    (
      'people',
      people == null
          ? null
          : () async {
              await people.people();
              await people.locations();
            },
    ),
    ('habits', habits == null ? null : () => habits.habits()),
    ('goals', goals == null ? null : () => goals.goals()),
    ('circadian rhythm', circadian == null ? null : () => circadian.rhythm()),
    (
      'events',
      events == null
          ? null
          : () async {
              await events.warm();
              await events.save();
            },
    ),
  ];
  for (final (name, step) in steps) {
    if (step == null) continue;
    try {
      await step();
      fetched.add(name);
    } on SignInRequiredException {
      return RefreshRecord(
        at: clock(),
        fetched: fetched,
        failed: failed,
        signedOut: true,
      );
    } catch (_) {
      failed.add(name);
    }
  }
  final expected = proposals == null || expects == null
      ? null
      : expectedProposal(started, times?.hints ?? const [], expects);
  final came = switch (expected) {
    null => true,
    // Not found for want of asking: ask again.
    _ when !proposalFetched => false,
    (:final at, hint: _) =>
      ((proposal?.claudeThrough ?? proposal?.through)?.isAfter(at) ?? false) ||
          // Asked to run only so far, it won't run on past then.
          (proposal?.kept ?? false) ||
          (status?.lastCompaction?.isAfter(at) ?? false),
  };
  return RefreshRecord(
    at: clock(),
    fetched: fetched,
    failed: failed,
    awaiting: came ? null : expected,
  );
}

/// Background updates, as the app sees them: the routines' times, read
/// from the server (or kept from before), when the next fetch is due
/// ([nextRefresh]) -- scheduled with Android's WorkManager as they load
/// -- and what the last one did. Fetching itself happens in the
/// background task ([refreshCaches]). Only Android has one: elsewhere,
/// nothing is scheduled, and [supported] says so. Best effort: a server
/// without the hints leaves them [unavailable], and the fallback stands.
/// How long after each it fetches, and how often again while a proposal
/// hasn't come, are the [settings]' -- rescheduled as they change.
///
/// The [weather], while it's on, is fetched on its own schedule, every
/// [AppSettings.weatherRefresh] -- rescheduled as either changes -- and
/// what its last fetch did is [weatherLast].
///
/// Where nothing runs in the background (a browser's tab), the app checks
/// while it's open instead ([startLive]): every [AppSettings.openRefresh],
/// and at the routines' times, as [liveNext] says -- and the weather every
/// [liveWeatherEvery] -- but not while it's out of sight ([pauseLive]).
class BackgroundRefresh extends ChangeNotifier {
  BackgroundRefresh({
    this.repository,
    AppSettings? settings,
    this.weather,
    bool? supported,
    DateTime Function()? clock,
    Future<void> Function(Duration delay)? schedule,
    Future<void> Function(Duration? every)? scheduleWeather,
    Future<RefreshRecord?> Function()? lastRecord,
    Future<WeatherRefreshRecord?> Function()? lastWeather,
  }) : settings = settings ?? AppSettings(persist: false),
       supported = supported ?? BackgroundSync.supported,
       _clock = clock ?? DateTime.now,
       _schedule = schedule ?? BackgroundSync.scheduleRefresh,
       _scheduleWeather = scheduleWeather ?? BackgroundSync.scheduleWeather,
       _lastRecord = lastRecord ?? RefreshRecord.load,
       _lastWeather = lastWeather ?? KeptWeather.lastBackground {
    _planned = _planning;
    this.settings.addListener(_settingsChanged);
    weather?.addListener(_weatherChanged);
    _weatherChanged();
  }

  /// The weather, to fetch in the background while it's on; null for
  /// none.
  final Weather? weather;
  final Future<void> Function(Duration? every) _scheduleWeather;
  final Future<WeatherRefreshRecord?> Function() _lastWeather;

  /// What the weather's last background fetch did; null if there's been
  /// none.
  WeatherRefreshRecord? weatherLast;

  /// How often the weather's fetched in the background now: null, not.
  Duration? get weatherEvery =>
      weather?.enabled ?? false ? settings.weatherRefresh : null;

  /// What the weather's fetches were last scheduled for; unset till
  /// they are.
  Duration? _weatherScheduled;
  var _weatherEverScheduled = false;

  void _weatherChanged() {
    _planLiveWeather();
    // Not till it's known whether it's on: that would drop the schedule
    // each time the app opens.
    if (!supported || !(weather?.loaded ?? false)) return;
    final every = weatherEvery;
    if (_weatherEverScheduled && every == _weatherScheduled) return;
    _weatherEverScheduled = true;
    _weatherScheduled = every;
    _scheduleWeather(every).catchError((Object _) {});
  }

  final ScheduleHintsRepository? repository;

  /// Where the delay after a routine, how often to fetch again, and which
  /// routines a proposal's expected after, are set.
  final AppSettings settings;

  /// What of the [settings] the next fetch is planned with.
  ({Duration delay, Duration? retry, AwaitedProposal? awaiting})
  get _planning => (
    delay: settings.refreshDelay,
    retry: settings.retryInterval,
    awaiting: _awaiting,
  );
  late ({Duration delay, Duration? retry, AwaitedProposal? awaiting}) _planned;

  /// The proposal the last fetch didn't find, if it's still expected.
  AwaitedProposal? get _awaiting => switch (last?.awaiting) {
    final a? when settings.expectsProposal(a.hint) => a,
    _ => null,
  };

  void _settingsChanged() {
    _weatherChanged();
    _planLive();
    if (_planning == _planned) return;
    _planned = _planning;
    notifyListeners();
    reschedule().catchError((Object _) {});
  }

  @override
  void dispose() {
    stopLive();
    settings.removeListener(_settingsChanged);
    weather?.removeListener(_weatherChanged);
    super.dispose();
  }

  /// What checks the server while the app's open, once [startLive]d:
  /// whether it could -- not while a dialog's open, say.
  Future<bool> Function()? _check;
  Timer? _liveTimer;
  Timer? _liveWeatherTimer;
  late DateTime _liveFrom;

  /// When the app last checked while it was open ([startLive]); null if
  /// it hasn't yet.
  DateTime? liveLast;

  /// Whether the app checks while it's open ([startLive]).
  bool get live => _check != null;

  /// How often the weather's fetched while the app's open ([startLive]):
  /// as often as the forecast changes.
  static const liveWeatherEvery = Duration(minutes: 15);

  /// How long to wait to check again, if the app couldn't.
  static const liveRetry = Duration(seconds: 30);

  /// Where nothing runs in the background: has the app [check] the server
  /// while it's open -- every [AppSettings.openRefresh], and at the
  /// routines' times, [AppSettings.refreshDelay] after each -- and fetch
  /// the weather every [liveWeatherEvery], while it's on.
  /// Elsewhere, it does nothing.
  void startLive(Future<bool> Function() check) {
    if (supported) return;
    _check = check;
    _liveFrom = _clock();
    _planLive();
    _planLiveWeather();
  }

  /// Whether the app's out of sight -- its tab hidden, say -- so it
  /// doesn't check ([pauseLive]).
  bool _paused = false;

  /// While the app's out of sight -- its tab in the background, or the
  /// window minimized -- checks nothing: no one's looking, and a tab left
  /// open would otherwise fetch everything every few minutes all night.
  /// [resumeLive] picks up again.
  void pauseLive() {
    _paused = true;
    _liveTimer?.cancel();
    _liveWeatherTimer?.cancel();
    _liveTimer = _liveWeatherTimer = _liveWeatherEvery = null;
  }

  /// Back in sight after [pauseLive]: checks at once if one came due while
  /// it was away, else when the next is due; and the weather on its
  /// schedule again.
  void resumeLive() {
    if (!_paused) return;
    _paused = false;
    _planLive();
    _planLiveWeather();
  }

  /// Stops what [startLive] started.
  void stopLive() {
    _check = null;
    _liveTimer?.cancel();
    _liveWeatherTimer?.cancel();
    _liveTimer = _liveWeatherTimer = _liveWeatherEvery = null;
  }

  /// When the app checks next while it's open: [AppSettings.openRefresh]
  /// after it last did, or after the next routine's time -- whichever's
  /// first. Null if neither's to come, or it doesn't check ([live]).
  DateTime? get liveNext {
    if (!live) return null;
    final every = settings.openRefresh;
    var at = every == null ? null : (liveLast ?? _liveFrom).add(every);
    final routine = nextRefresh(
      _clock(),
      hints?.hints ?? const [],
      delay: settings.refreshDelay,
      retry: null,
    );
    if (routine.hint != null && (at == null || routine.at.isBefore(at))) {
      at = routine.at;
    }
    return at;
  }

  void _planLive() {
    if (_check == null || _paused) return;
    _liveTimer?.cancel();
    final at = liveNext;
    if (at == null) return;
    final wait = at.difference(_clock());
    _liveTimer = Timer(wait.isNegative ? Duration.zero : wait, _checkLive);
  }

  Future<void> _checkLive() async {
    final check = _check;
    if (check == null) return;
    var checked = false;
    try {
      checked = await check();
    } catch (_) {
      // Checked, all the same: what it shows says how it went.
      checked = true;
    }
    if (!checked) {
      _liveTimer?.cancel();
      if (_paused) return;
      _liveTimer = Timer(liveRetry, _checkLive);
      return;
    }
    liveLast = _clock();
    notifyListeners();
    _planLive();
  }

  /// What the weather's live fetches were last planned for, so they're
  /// planned again only as that changes.
  Duration? _liveWeatherEvery;

  void _planLiveWeather() {
    final weather = this.weather;
    if (_check == null || _paused || weather == null) return;
    final every = weather.enabled ? liveWeatherEvery : null;
    if (every == _liveWeatherEvery && _liveWeatherTimer != null) return;
    _liveWeatherTimer?.cancel();
    _liveWeatherTimer = null;
    _liveWeatherEvery = every;
    if (every == null) return;
    _liveWeatherTimer = Timer.periodic(
      every,
      (_) => weather.refresh(force: true).catchError((Object _) {}),
    );
  }

  /// Whether background fetches run here: on Android.
  final bool supported;
  final DateTime Function() _clock;
  final Future<void> Function(Duration delay) _schedule;
  final Future<RefreshRecord?> Function() _lastRecord;

  /// The routines' times; null until they're loaded, or if they can't be.
  ScheduleHints? hints;

  /// Whether the server couldn't give them: an older server, say.
  bool unavailable = false;

  /// What the last background fetch did; null if there's been none.
  RefreshRecord? last;

  /// Now, as it tells it.
  DateTime get now => _clock();

  /// When the next is due, and why.
  RefreshPlan get next => nextRefresh(
    _clock(),
    hints?.hints ?? const [],
    delay: settings.refreshDelay,
    retry: settings.retryInterval,
    awaiting: _awaiting,
  );

  /// Loads the times -- kept from before, then afresh -- and what the last
  /// fetch did, and schedules the next fetch.
  Future<void> load() async {
    await settings.load();
    final repository = this.repository;
    if (repository != null) {
      hints ??= await repository.cachedHints();
      notifyListeners();
      try {
        hints = await repository.hints();
        unavailable = false;
      } catch (_) {
        unavailable = true;
      }
    }
    last = await _lastRecord();
    if (weather != null) weatherLast = await _lastWeather();
    _planned = _planning;
    notifyListeners();
    _planLive();
    await reschedule();
  }

  /// Schedules the next fetch, in place of any already scheduled.
  Future<void> reschedule() async {
    if (!supported) return;
    final delay = next.at.difference(_clock());
    await _schedule(delay.isNegative ? Duration.zero : delay);
  }

  /// The nearest [BackgroundRefreshScope]'s, or null if there's none.
  static BackgroundRefresh? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BackgroundRefreshScope>()?.refresh;
}

/// Makes a [BackgroundRefresh] available to everything below it.
class BackgroundRefreshScope extends InheritedWidget {
  const BackgroundRefreshScope({
    super.key,
    required this.refresh,
    required super.child,
  });

  final BackgroundRefresh refresh;

  @override
  bool updateShouldNotify(BackgroundRefreshScope oldWidget) =>
      refresh != oldWidget.refresh;
}
