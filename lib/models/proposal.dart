import 'event.dart';
import 'goal.dart';
import 'goal_changes.dart';
import 'proposed_stories.dart';
import 'note.dart';
import 'proposal_layer.dart';

export 'proposal_layer.dart';

/// Where a [Proposal] is: awaiting the user's review, or Claude's
/// (while any note is open), being applied, applied, or given up.
enum ProposalState {
  awaitingReview('awaiting_review'),
  awaitingClaude('awaiting_claude'),
  applying('applying'),
  applied('applied'),
  abandoned('abandoned');

  const ProposalState(this.json);

  /// As the server writes it.
  final String json;

  static ProposalState parse(Object? json) => values.firstWhere(
    (s) => s.json == json,
    orElse: () => ProposalState.awaitingReview,
  );

  /// Whether it's still to be confirmed, or given up.
  bool get open => this == awaitingReview || this == awaitingClaude;
}

/// What a [Proposal] says happened to one of its events.
enum ProposalEventStatus {
  /// As planned.
  onSchedule('on_schedule'),

  /// Happened, but differently: moved, renamed, or its actions or facts
  /// set.
  adjusted('adjusted'),

  /// Happened, unplanned: it's made when the proposal's applied.
  created('new'),

  /// Didn't happen.
  cancelled('cancelled'),

  /// Folded into another event.
  merged('merged'),

  /// Still to come, after the proposal's `through`: the plan, untouched.
  planned('planned');

  const ProposalEventStatus(this.json);

  /// As the server writes it.
  final String json;

  static ProposalEventStatus parse(Object? json) => values.firstWhere(
    (s) => s.json == json,
    orElse: () => ProposalEventStatus.onSchedule,
  );
}

/// Who decided what a [ProposalEvent] is: Claude, or the user.
enum DecidedBy { claude, user }

/// One event as a revision of a [Proposal] leaves it, mirroring an item of
/// `get_proposal`'s `events`.
class ProposalEvent {
  const ProposalEvent({
    required this.id,
    required this.start,
    required this.end,
    required this.status,
    this.summary,
    this.description,
    this.actionShares = const [],
    this.goals = const [],
    this.facts,
    this.plannedStart,
    this.plannedEnd,
    this.decidedBy,
    this.historyUntil,
    this.countsAgainstFollowThrough,
    this.followThrough = const [],
    this.revisited = false,
    this.cutBy,
    this.coveredBy,
    this.cutBySummary,
    this.coveredBySummary,
    this.properties = const {},
  });

  /// The calendar event's id, or, for one the proposal creates, its key
  /// (`<proposal>c<n>` for Claude's, `<proposal>u<n>` for the user's).
  final String id;
  final DateTime start;
  final DateTime end;
  final ProposalEventStatus status;
  final String? summary;
  final String? description;

  /// Its actions, and how much of it each takes.
  final List<ActionShare> actionShares;

  /// The ids of its actions.
  List<String> get actionIds => [for (final a in actionShares) a.actionId];

  /// Its actions as the server takes them.
  List<Object> get actionIdsJson => [for (final a in actionShares) a.toJson()];

  /// The goals it's for, and how much of it each takes.
  final List<GoalShare> goals;

  /// As the server sends them (see Facts).
  final Map<String, Object?>? facts;

  /// Where the plan had it, for one it moved.
  final DateTime? plannedStart;
  final DateTime? plannedEnd;
  final DecidedBy? decidedBy;

  /// Where history ends inside it, for one that starts before the
  /// proposal's window: the part before can't change.
  final DateTime? historyUntil;

  /// For a cancelled one, whether it counts against the follow-through of
  /// whoever a follow-through trait tracks it for -- a commitment dropped
  /// -- rather than being a change of plan.
  final bool? countsAgainstFollowThrough;

  /// For a cancelled one that counts, who it counts against, with the
  /// trait: "Sam (Reliable)".
  final List<String> followThrough;

  /// Whether it's an event an earlier compaction settled, revisited for a
  /// historical note -- one written for a time it covers: what happened at it
  /// can change, but not when.
  final bool revisited;

  /// For an event no decision changed that the proposal's layer -- what's
  /// decided -- runs into: the layer event (by id or key) that cut it
  /// short, or split it ([cutBy]; a later piece of it is new, keyed
  /// `<id>~N`), or covered it whole ([coveredBy]; it's cancelled), and
  /// that event's summary. Worked out again on every revision, never
  /// decided: none from a server before the layer.
  final String? cutBy;
  final String? coveredBy;
  final String? cutBySummary;
  final String? coveredBySummary;

  /// Whether the layer cut it short, or split it.
  bool get cut => cutBy != null;

  /// Whether the layer covered it whole: it doesn't happen, as a cancel.
  bool get covered => coveredBy != null;

  /// Whether the layer cut or covered it: nothing decided it.
  bool get implied => cut || covered;

  /// What cut or covered it, as the user knows it: its summary, or else
  /// its id.
  String? get impliedByName => switch ((cutBy, coveredBy)) {
    (final by?, _) => _named(cutBySummary, by),
    (_, final by?) => _named(coveredBySummary, by),
    _ => null,
  };

  static String _named(String? summary, String id) =>
      summary != null && summary.trim().isNotEmpty ? summary : id;

  /// Whether it's a later piece of an event the layer split, made when
  /// the proposal's applied: `<id>~N`.
  bool get splitPiece => id.contains('~');

  /// As the server sent it.
  final Map<String, Object?> properties;

  /// Whether it's part of what happened, to confirm: not the plan after
  /// `through`.
  bool get reviewed => status != ProposalEventStatus.planned;

  /// Whether it happens, in the proposal: not cancelled or merged.
  bool get live =>
      status != ProposalEventStatus.cancelled &&
      status != ProposalEventStatus.merged;

  /// Whether the proposal changes it: what happened at it isn't as
  /// planned, or it's moved from where the plan had it.
  bool get changed =>
      moved ||
      (status != ProposalEventStatus.planned &&
          status != ProposalEventStatus.onSchedule);

  /// Whether the proposal moves it from where the plan had it.
  bool get moved =>
      (plannedStart != null && !plannedStart!.isAtSameMomentAs(start)) ||
      (plannedEnd != null && !plannedEnd!.isAtSameMomentAs(end));

  /// From an item of `get_proposal`'s `events`; null if it has no times,
  /// of its own or the calendar's.
  static ProposalEvent? fromJson(Map<String, dynamic> json) {
    DateTime? time(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;
    final start = time(json['start']) ?? time(json['planned_start']);
    final end = time(json['end']) ?? time(json['planned_end']);
    if (start == null || end == null) return null;
    return ProposalEvent(
      id: '${json['id']}',
      start: start,
      end: end,
      status: ProposalEventStatus.parse(json['status']),
      summary: json['summary'] as String?,
      description: json['description'] as String?,
      actionShares: [
        for (final a in json['action_ids'] as List? ?? [])
          ?ActionShare.fromJson(a),
      ],
      goals: [
        for (final g in json['goals'] as List? ?? []) ?GoalShare.fromJson(g),
      ],
      facts: (json['facts'] as Map?)?.cast<String, Object?>(),
      plannedStart: time(json['planned_start']),
      plannedEnd: time(json['planned_end']),
      decidedBy: switch (json['decided_by']) {
        'claude' => DecidedBy.claude,
        'user' => DecidedBy.user,
        _ => null,
      },
      historyUntil: time(json['history_until']),
      countsAgainstFollowThrough:
          json['counts_against_follow_through'] as bool?,
      followThrough: [
        for (final f in json['follow_through'] as List? ?? []) '$f',
      ],
      revisited: json['revisited'] == true,
      cutBy: json['cut_by'] as String?,
      coveredBy: json['covered_by'] as String?,
      cutBySummary: json['cut_by_summary'] as String?,
      coveredBySummary: json['covered_by_summary'] as String?,
      properties: Map.unmodifiable(json),
    );
  }

  /// [event], one of the calendar's, as a proposal takes it in: on
  /// schedule, where the calendar has it.
  static ProposalEvent? takenIn(Event event) => fromJson({
    ...event.toJson(),
    'status': ProposalEventStatus.onSchedule.json,
    'planned_start': localIsoTimestamp(event.start),
    'planned_end': localIsoTimestamp(event.end),
  });

  /// The proposal's fields, not the event's.
  static const _proposalOnly = {
    'status',
    'planned_start',
    'planned_end',
    'decided_by',
    'history_until',
    'counts_against_follow_through',
    'follow_through',
    'revisited',
    'cut_by',
    'covered_by',
    'cut_by_summary',
    'covered_by_summary',
  };

  /// It as an [Event], to show and edit like the calendar's: over
  /// [calendar], the calendar's own event if it has one, for what the
  /// proposal leaves out (its priority, its actions' names). A cancelled
  /// or merged one is cancelled. The actions the proposal adds are named
  /// from [added], by ref.
  Event toEvent([Event? calendar, Map<String, String> added = const {}]) =>
      Event.fromJson({
        ...?calendar?.properties,
        for (final MapEntry(:key, :value) in properties.entries)
          if (!_proposalOnly.contains(key)) key: value,
        // Names for the calendar's own actions only: the proposal may have
        // changed them.
        if (actionIds.any(added.containsKey))
          'action_names': [for (final id in actionIds) added[id]]
        else if (calendar != null && !_sameIds(calendar.actionIds, actionIds))
          'action_names': null,
        // Its own priority, as the proposal has it, over what its actions
        // gave it on the calendar.
        if (properties['priority'] case final int priority)
          'effective_priority': priority,
        'is_cancelled': !live,
      });

  static bool _sameIds(List<String> a, List<String> b) =>
      a.length == b.length &&
      [for (var i = 0; i < a.length; i++) a[i] == b[i]].every((same) => same);
}

/// A note the user left for Claude on a [Proposal] (or the server's own,
/// when it needs Claude), and Claude's reply.
class ProposalFeedback {
  const ProposalFeedback({
    required this.id,
    required this.text,
    this.eventId,
    this.at,
    this.byUser = true,
    this.created,
    this.status = FeedbackStatus.open,
    this.reply,
    this.answeredIn,
    this.noteId,
  });

  /// `<proposal>f<n>`.
  final String id;
  final String text;

  /// The event it's about, if it's about one: an event id or a key.
  final String? eventId;

  /// The time it's about, if it's about one.
  final DateTime? at;

  /// Whether the user wrote it; else the server did.
  final bool byUser;
  final DateTime? created;
  final FeedbackStatus status;

  /// Claude's reply, once it's answered.
  final String? reply;

  /// The revision that answered it.
  final int? answeredIn;

  /// The time note it's about, if it's about one.
  final String? noteId;

  bool get open => status == FeedbackStatus.open;

  static final _quote = RegExp(r'^Re: “(.*)”\n\n');

  /// The point of Claude's recap it answers, as [answering] quoted it --
  /// null for a note that answers none.
  String? get quoted => _quote.firstMatch(text)?.group(1);

  /// What the user wrote: [text] after the point it answers, if it quotes
  /// one.
  String get body => switch (_quote.firstMatch(text)) {
    final m? => text.substring(m.end),
    null => text,
  };

  /// A note's [text] answering [point]: the point quoted, on a line of its
  /// own, then a blank line and [text]. Claude reads which doubt it
  /// answers; the app, which point to show it under.
  static String answering(RecapPoint point, String text) =>
      'Re: “${point.quote}”\n\n$text';

  factory ProposalFeedback.fromJson(Map<String, dynamic> json) =>
      ProposalFeedback(
        id: '${json['id']}',
        text: json['text'] as String? ?? '',
        eventId: json['event_id'] as String?,
        at: switch (json['at']) {
          final String at => DateTime.tryParse(at),
          _ => null,
        },
        byUser: json['by'] != 'server',
        created: switch (json['created']) {
          final String at => DateTime.tryParse(at),
          _ => null,
        },
        status: switch (json['status']) {
          'answered' => FeedbackStatus.answered,
          'withdrawn' => FeedbackStatus.withdrawn,
          _ => FeedbackStatus.open,
        },
        reply: json['reply'] as String?,
        answeredIn: (json['answered_in'] as num?)?.toInt(),
        noteId: json['note_id'] as String?,
      );

  ProposalFeedback withStatus(FeedbackStatus status) => ProposalFeedback(
    id: id,
    text: text,
    eventId: eventId,
    at: at,
    byUser: byUser,
    created: created,
    status: status,
    reply: reply,
    answeredIn: answeredIn,
    noteId: noteId,
  );
}

enum FeedbackStatus { open, answered, withdrawn }

/// What a [RecapPoint] is: Claude's [overview], something it [did], or
/// something it's [unsure] of.
enum RecapKind { overview, did, unsure }

/// One point of Claude's [ProposalRecap]: its [text], in Markdown, and the
/// events (ids or keys), time notes and goal changes (by goal id) it's
/// about.
class RecapPoint {
  const RecapPoint({
    required this.kind,
    required this.text,
    this.eventIds = const [],
    this.noteIds = const [],
    this.goalIds = const [],
  });

  final RecapKind kind;
  final String text;
  final List<String> eventIds;
  final List<String> noteIds;

  /// The goals whose changes ([Proposal.goalChanges]) it's about.
  final List<String> goalIds;

  /// It as a note answering it quotes it: on one line, cut short.
  String get quote {
    final line = text.replaceAll(RegExp(r'\s+'), ' ').replaceAll('”', '"');
    final trimmed = line.trim();
    return trimmed.length <= 120
        ? trimmed
        : '${trimmed.substring(0, 119).trimRight()}…';
  }

  static RecapPoint? fromJson(RecapKind kind, Object? json) => switch (json) {
    {'text': final String text} when text.trim().isNotEmpty => RecapPoint(
      kind: kind,
      text: text,
      eventIds: [for (final id in json['event_ids'] as List? ?? []) '$id'],
      noteIds: [for (final id in json['note_ids'] as List? ?? []) '$id'],
      goalIds: [for (final id in json['goal_ids'] as List? ?? []) '$id'],
    ),
    _ => null,
  };
}

/// Claude's account of a [Proposal], mirroring `get_proposal`'s `recap`:
/// an [overview], what it [did], and what it's [unsure] of -- written for
/// [revision], which the user's edits may have gone past.
class ProposalRecap {
  const ProposalRecap({
    this.overview,
    this.did = const [],
    this.unsure = const [],
    this.revision,
  });

  final RecapPoint? overview;
  final List<RecapPoint> did;
  final List<RecapPoint> unsure;
  final int? revision;

  /// Every point, in the order they're read: the overview, what Claude
  /// did, then what it's unsure of.
  List<RecapPoint> get points => [?overview, ...did, ...unsure];

  /// Null for none, or one with nothing in it.
  static ProposalRecap? fromJson(Object? json, {int? revision}) {
    if (json is! Map) return null;
    final overview = switch (json['overview']) {
      final String text when text.trim().isNotEmpty => RecapPoint(
        kind: RecapKind.overview,
        text: text,
      ),
      _ => null,
    };
    List<RecapPoint> points(RecapKind kind, String key) => [
      for (final p in json[key] as List? ?? []) ?RecapPoint.fromJson(kind, p),
    ];
    final recap = ProposalRecap(
      overview: overview,
      did: points(RecapKind.did, 'did'),
      unsure: points(RecapKind.unsure, 'unsure'),
      revision: revision,
    );
    return recap.points.isEmpty ? null : recap;
  }
}

/// A compaction under review: "this is what happened from [windowStart]
/// to [through]", as its current [revision] has it, mirroring
/// `get_proposal`. Claude prepares it; the user edits it, or leaves notes
/// for Claude ([feedback]), and only the user's confirmation applies it.
class Proposal {
  const Proposal({
    required this.id,
    required this.revision,
    required this.state,
    required this.windowStart,
    required this.through,
    this.claudeThrough,
    this.requestedThrough,
    this.sentLayerEnd,
    this.events,
    this.lastPlanned = false,
    this.problem,
    this.reason,
    this.byUser = false,
    this.warnings = const [],
    this.timeline,
    this.notes = const [],
    this.additions = const [],
    this.settledAdditions = const [],
    this.goalChanges = const [],
    this.settledGoalChanges = const [],
    this.traitExamples = const [],
    this.settledTraitExamples = const [],
    this.feedback = const [],
    this.userEdits = const [],
    this.changedSince = const {},
    this.replaced = const [],
    this.recap,
    this.factSummaries = const [],
    this.calendarEdits = const [],
  });

  /// 12 hex digits.
  final String id;

  /// The current revision, numbered from 1: only it can be confirmed.
  final int revision;
  final ProposalState state;

  /// Where it starts: the last confirmed proposal's [through], where
  /// history ends.
  final DateTime windowStart;

  /// Where what happened ends, and the plan goes on.
  final DateTime through;

  /// Where Claude's own revision ran to: from there to [through], the
  /// user extended it. Null from a server that doesn't say -- or as
  /// [through].
  final DateTime? claudeThrough;

  /// The time it was asked to run to, when not now -- through yesterday,
  /// say: Claude's revisions keep to it rather than running on to now,
  /// until it's extended. Null for one that runs to now, or from a server
  /// that doesn't say.
  final DateTime? requestedThrough;

  /// Whether it was asked to run only so far: it isn't going to run on
  /// to now by itself.
  bool get kept => requestedThrough != null;

  /// Whether the user extended it past where Claude's revision ran to.
  bool get extended => claudeThrough?.isBefore(through) ?? false;

  /// Where its layer ends, as the server said: null from a server before
  /// the layer.
  final DateTime? sentLayerEnd;

  /// Where its layer ends: [through], or later where the last decided
  /// event going on at [through] ends -- an end the user set past it. The
  /// layer is drawn over the calendar from [windowStart] to here; past
  /// it, events are the calendar's.
  DateTime get layerEnd {
    final worked = layerEndOf(events ?? const [], through);
    return switch (sentLayerEnd) {
      final sent? when sent.isAfter(worked) => sent,
      _ => worked,
    };
  }

  /// The calendar writes the user made by hand while it was open, around
  /// its layer: abandoning it leaves them, and the dialog that asks
  /// lists them. None from a server that doesn't say.
  final List<CalendarEdit> calendarEdits;

  /// Whether [time] is in the stretch the user extended it by.
  bool inExtension(DateTime time) =>
      extended && time.isAfter(claudeThrough!) && !time.isAfter(through);

  /// Every event of its span, as it leaves them, and those it creates:
  /// from the one that ended just before [windowStart] through its last
  /// night -- the end-of-day sleep that ends after [through] -- those
  /// after [through] `planned`. They're all its plan: nothing is moved to
  /// make room, so one still to come is in it for what's moved to keep
  /// clear of, and confirming checks it hasn't changed. Null when it no
  /// longer plans, with [problem] saying why.
  final List<ProposalEvent>? events;

  /// Whether [events] are as it last planned, kept by the app from an
  /// earlier answer: it no longer plans, and the server gave none.
  final bool lastPlanned;

  /// Whether it plans against the calendar as it is: it can be edited,
  /// and confirmed as shown.
  bool get plans => events != null && !lastPlanned;
  final String? problem;

  /// Why this revision was made: "proposed", "user edit", "recheck"...
  final String? reason;

  /// Whether the user's edit made this revision.
  final bool byUser;
  final List<String> warnings;

  /// The notes beside the events, as text.
  final String? timeline;

  /// The notes in its window, by time, and what became of each.
  final List<ProposalNote> notes;

  /// The people, actions, locations and goals its decisions add, made when it's
  /// applied: until then, named by their refs.
  final List<ProposalAddition> additions;

  /// The new people [goal], one of [additions], names that are still to
  /// settle -- less those [settling] already, in changes waiting to be
  /// saved: the server makes a goal only once they're settled, or with
  /// them.
  List<ProposalAddition> newPeopleOf(
    ProposalAddition goal, {
    Set<String> settling = const {},
  }) {
    final named = {...goal.withIds, ...goal.forIds}.difference(settling);
    return [
      for (final a in additions)
        if (a.kind == AdditionKind.person && named.contains(a.ref)) a,
    ];
  }

  /// Those of [additions] the user settled, no longer listed there:
  /// made, found among those already there, or dropped.
  final List<AdditionSettled> settledAdditions;

  /// The names of [additions], by ref.
  Map<String, String> get addedNames => {
    for (final a in additions) a.ref: a.name,
  };

  /// The changes it makes to goals there are -- done, missed or obsolete
  /// -- when it's applied: Claude's, less those the user applied or
  /// dropped, with the user's over them where they changed one.
  final List<ProposalGoalChange> goalChanges;

  /// The goal changes the user settled: applied now, dropped, or changed.
  final List<GoalChangeSettled> settledGoalChanges;

  /// The stories of traits done well it adds when it's applied: Claude's,
  /// less those the user dropped, with the user's changes over them, and
  /// the user's own. None from a server without them.
  final List<ProposedStory> traitExamples;

  /// The stories the user settled: dropped, or changed.
  final List<StoryEdit> settledTraitExamples;

  /// The change [goalChanges] makes to the goal [goalId], if it makes one.
  ProposalGoalChange? goalChange(String? goalId) {
    if (goalId == null) return null;
    for (final c in goalChanges) {
      if (c.goalId == goalId) return c;
    }
    return null;
  }

  /// The cancelled events of what happened -- those the layer covers
  /// among them: each counting against follow-through, or not.
  List<ProposalEvent> get cancels => [
    for (final e in reviewed)
      if (e.status == ProposalEventStatus.cancelled) e,
  ];
  final List<ProposalFeedback> feedback;

  /// The user's edits, each as `amend_proposal` took it.
  final List<Map<String, Object?>> userEdits;

  /// The ids (and keys) of the events whose outcome changed since the
  /// revision asked about.
  final Set<String> changedSince;

  /// After an amend, the ids of the events whose newer change from
  /// Claude it overrode.
  final List<String> replaced;

  /// Claude's account of its last revision: what it did, and what it's
  /// unsure of. Null from a server that doesn't say.
  final ProposalRecap? recap;

  /// The trait fact summaries it rewrites, each beside the person's
  /// summary as it is now: applied with it.
  final List<ProposedSummary> factSummaries;

  /// The events (ids or keys) the user's edits changed since Claude wrote
  /// [recap]: what it says of them may no longer hold.
  Set<String> get editedSinceRecap {
    final since = recap?.revision;
    if (since == null) return const {};
    return {
      for (final e in userEdits)
        if (e['status'] != 'inapplicable' &&
            e['status'] != 'replaced' &&
            ((e['base_revision'] as num?)?.toInt() ?? 0) >= since)
          ?switch (e) {
            {'event_id': final String id} => id,
            {'edit': {'event_id': final String id}} => id,
            // A create's key is its edit's id.
            {'edit': {'action': 'create'}, 'id': final String id} => id,
            _ => null,
          },
    };
  }

  /// The notes for Claude answering [point] of its recap, oldest first.
  List<ProposalFeedback> answersTo(RecapPoint point) => [
    for (final f in feedback)
      if (f.status != FeedbackStatus.withdrawn && f.quoted == point.quote) f,
  ];

  /// The notes for Claude that answer no point of its recap as it stands.
  List<ProposalFeedback> get notesForClaude {
    final quotes = {for (final p in recap?.points ?? const []) p.quote};
    return [
      for (final f in feedback)
        if (f.status != FeedbackStatus.withdrawn && !quotes.contains(f.quoted))
          f,
    ];
  }

  /// The notes still waiting on Claude.
  List<ProposalFeedback> get openFeedback => [
    for (final f in feedback)
      if (f.open) f,
  ];

  /// Whether it can be confirmed: no note is waiting on Claude. One that
  /// no longer plans can be too: that hands it to Claude.
  bool get confirmable =>
      state == ProposalState.awaitingReview && openFeedback.isEmpty;

  /// The settled events it revisits for historical notes, in time order.
  List<ProposalEvent> get revisited => [
    for (final e in events ?? const <ProposalEvent>[])
      if (e.revisited) e,
  ];

  /// The events of what happened, to confirm.
  List<ProposalEvent> get reviewed => [
    for (final e in events ?? const <ProposalEvent>[])
      if (e.reviewed) e,
  ];

  ProposalEvent? event(String? id) {
    if (id == null) return null;
    for (final e in events ?? const <ProposalEvent>[]) {
      if (e.id == id) return e;
    }
    return null;
  }

  /// Whether [start] to [end] is in what happened.
  bool covers(DateTime start, DateTime end) =>
      start.isBefore(through) && end.isAfter(windowStart);

  /// This, with [earlier]'s events if it no longer plans and [earlier] --
  /// the same proposal, as it was -- did, or had its own kept: shown as
  /// it last planned.
  Proposal keepingPlanOf(Proposal? earlier) => switch (earlier) {
    Proposal(:final id, events: final kept?)
        when events == null && id == this.id =>
      copyWith(events: kept, lastPlanned: true),
    _ => this,
  };

  factory Proposal.fromJson(Map<String, dynamic> json) => Proposal(
    id: '${json['id']}',
    revision: (json['revision'] as num).toInt(),
    state: ProposalState.parse(json['state']),
    windowStart: DateTime.parse(
      (json['window_start'] ?? json['from']) as String,
    ),
    through: DateTime.parse(json['through'] as String),
    claudeThrough: switch (json['claude_through']) {
      final String t => DateTime.parse(t),
      _ => null,
    },
    requestedThrough: switch (json['requested_through']) {
      final String t => DateTime.tryParse(t),
      _ => null,
    },
    sentLayerEnd: switch (json['layer_end']) {
      final String t => DateTime.tryParse(t),
      _ => null,
    },
    events: switch (json['events']) {
      final List events => [
        for (final e in events)
          ?ProposalEvent.fromJson((e as Map).cast<String, dynamic>()),
      ],
      _ => null,
    },
    lastPlanned: json['last_planned'] == true,
    problem: json['problem'] as String?,
    reason: json['reason'] as String?,
    byUser: json['by'] == 'user',
    warnings: [for (final w in json['warnings'] as List? ?? []) '$w'],
    timeline: switch (json['timeline']) {
      {'text': final String text} => text,
      final String text => text,
      _ => null,
    },
    notes: ProposalNote.allFrom(json),
    additions: ProposalAddition.allFrom(json['additions']),
    settledAdditions: [
      for (final s in (json['settled_additions'] as List? ?? []).cast<Map>())
        ?AdditionSettled.fromJson(s.cast<String, Object?>()),
    ],
    goalChanges: [
      for (final c in json['goal_changes'] as List? ?? const [])
        if (c is Map) ?ProposalGoalChange.fromJson(c.cast<String, Object?>()),
    ],
    settledGoalChanges: [
      for (final s in json['settled_goal_changes'] as List? ?? const [])
        if (s is Map) ?GoalChangeSettled.fromJson(s.cast<String, Object?>()),
    ],
    traitExamples: [
      for (final e in json['trait_examples'] as List? ?? const [])
        if (e is Map) ?ProposedStory.fromJson(e.cast<String, Object?>()),
    ],
    settledTraitExamples: [
      for (final s in json['settled_trait_examples'] as List? ?? const [])
        if (s is Map) ?StoryEdit.fromJson(s.cast<String, Object?>()),
    ],
    feedback: [
      for (final f in json['feedback'] as List? ?? [])
        ProposalFeedback.fromJson((f as Map).cast<String, dynamic>()),
    ],
    userEdits: [
      for (final e in json['user_edits'] as List? ?? [])
        (e as Map).cast<String, Object?>(),
    ],
    changedSince: {
      for (final id in json['changed_since'] as List? ?? []) '$id',
    },
    replaced: [for (final id in json['replaced'] as List? ?? []) '$id'],
    recap: ProposalRecap.fromJson(
      json['recap'],
      revision: (json['recap_revision'] as num?)?.toInt(),
    ),
    factSummaries: [
      for (final s in json['fact_summaries'] as List? ?? const [])
        if (s is Map) ?ProposedSummary.fromJson(s.cast()),
    ],
    calendarEdits: [
      for (final e in json['calendar_edits'] as List? ?? const [])
        if (e is Map) ?CalendarEdit.fromJson(e.cast()),
    ],
  );

  Proposal copyWith({
    int? revision,
    DateTime? through,
    ProposalState? state,
    List<ProposalEvent>? events,
    bool? lastPlanned,
    List<ProposalFeedback>? feedback,
    List<Map<String, Object?>>? userEdits,
    Set<String>? changedSince,
    List<String>? replaced,
    String? reason,
    bool? byUser,
    List<ProposalNote>? notes,
    List<ProposalAddition>? additions,
    List<AdditionSettled>? settledAdditions,
    List<ProposalGoalChange>? goalChanges,
    List<GoalChangeSettled>? settledGoalChanges,
    List<ProposedStory>? traitExamples,
    List<StoryEdit>? settledTraitExamples,
  }) => Proposal(
    id: id,
    revision: revision ?? this.revision,
    state: state ?? this.state,
    windowStart: windowStart,
    through: through ?? this.through,
    // Claude's end, kept where the user extends it.
    claudeThrough: claudeThrough ?? this.through,
    // Kept to a time, it keeps to the one it's extended to.
    requestedThrough: switch (requestedThrough) {
      final _? => through ?? this.through,
      null => null,
    },
    sentLayerEnd: sentLayerEnd,
    events: events ?? this.events,
    lastPlanned: lastPlanned ?? this.lastPlanned,
    problem: problem,
    reason: reason ?? this.reason,
    byUser: byUser ?? this.byUser,
    warnings: warnings,
    timeline: timeline,
    notes: notes ?? this.notes,
    additions: additions ?? this.additions,
    settledAdditions: settledAdditions ?? this.settledAdditions,
    goalChanges: goalChanges ?? this.goalChanges,
    settledGoalChanges: settledGoalChanges ?? this.settledGoalChanges,
    traitExamples: traitExamples ?? this.traitExamples,
    settledTraitExamples: settledTraitExamples ?? this.settledTraitExamples,
    feedback: feedback ?? this.feedback,
    userEdits: userEdits ?? this.userEdits,
    changedSince: changedSince ?? this.changedSince,
    replaced: replaced ?? this.replaced,
    recap: recap,
    factSummaries: factSummaries,
    calendarEdits: calendarEdits,
  );
}

/// A trait fact summary a [Proposal] rewrites, mirroring an item of
/// `get_proposal`'s `fact_summaries`: [summary], the whole of it, for
/// [personId]'s [fact] ("trait id/fact id"), and theirs as it is now
/// ([previous]; null for none yet).
class ProposedSummary {
  const ProposedSummary({
    required this.personId,
    required this.fact,
    required this.summary,
    this.previous,
  });

  final String personId;
  final String fact;
  final String summary;
  final String? previous;

  static ProposedSummary? fromJson(Map<String, dynamic> json) {
    final (person, fact) = (json['person_id'], json['fact']);
    if (person is! String || fact is! String) return null;
    return ProposedSummary(
      personId: person,
      fact: fact,
      summary: json['summary'] as String? ?? '',
      previous: switch (json['previous']) {
        final String text when text.trim().isNotEmpty => text,
        _ => null,
      },
    );
  }
}

/// What a [ProposalAddition] is.
enum AdditionKind {
  person('people', 'Person'),
  action('actions', 'Action'),
  location('locations', 'Location'),
  goal('goals', 'Goal');

  const AdditionKind(this.json, this.label);

  /// Its list in `additions`.
  final String json;
  final String label;
}

/// A person, action, location or goal a [Proposal]'s decisions add,
/// mirroring an item of `get_proposal`'s `additions`: named by its [ref]
/// ("new: priya") wherever an id would go, until it's made, when the
/// proposal's applied. A goal is one Claude proposes from what the notes
/// say the user means to do, or told someone they would.
class ProposalAddition {
  const ProposalAddition({
    required this.ref,
    required this.kind,
    required this.name,
    this.fields = const {},
  });

  final String ref;
  final AdditionKind kind;
  final String name;

  /// As the server sent it: a person's context, a location's hint, an
  /// action's group and priority, a goal's deadline and people...
  final Map<String, Object?> fields;

  /// What tells it apart: a person's context, or a location's hint.
  String? get detail => switch (kind) {
    AdditionKind.person => fields['context'] as String?,
    AdditionKind.location => fields['hint'] as String?,
    AdditionKind.action || AdditionKind.goal => null,
  };

  /// A goal's: when it's due, and who it's done with and for -- people
  /// and circles, by id or ref, a plain circle with its except.
  String? get deadline => fields['deadline'] as String?;
  List<Named> get withWhom => Named.listFromJson(fields['with_ids']);
  List<Named> get forWhom => Named.listFromJson(fields['for_ids']);
  List<String> get withIds => namedIds(withWhom);
  List<String> get forIds => namedIds(forWhom);

  /// The proposal's `additions`, people first, then actions, then
  /// locations, then goals.
  static List<ProposalAddition> allFrom(Object? additions) => [
    if (additions is Map)
      for (final kind in AdditionKind.values)
        for (final item in (additions[kind.json] as List? ?? []).cast<Map>())
          if (item['ref'] case final String ref)
            ProposalAddition(
              ref: ref,
              kind: kind,
              // A goal's is its title.
              name: switch (item['name'] ?? item['title']) {
                final String name when name.trim().isNotEmpty => name,
                _ => ref,
              },
              fields: Map.unmodifiable(item.cast<String, Object?>()),
            ),
  ];
}

/// How the user settled one of a proposal's additions.
enum AdditionUse {
  /// Made now, perhaps renamed.
  create,

  /// One already there.
  existing,

  /// Not real: taken out of every event.
  drop;

  static AdditionUse? parse(Object? json) {
    for (final use in values) {
      if (use.name == json) return use;
    }
    return null;
  }
}

/// One of a proposal's additions the user settled, mirroring an item of
/// `get_proposal`'s `settled_additions`: [ref]'s [use], and the [id] it's
/// named by now -- none, dropped.
class AdditionSettled {
  const AdditionSettled({required this.ref, required this.use, this.id});

  final String ref;
  final AdditionUse use;
  final String? id;

  static AdditionSettled? fromJson(Map<String, Object?> json) =>
      switch ((json['ref'], AdditionUse.parse(json['use']))) {
        (final String ref, final use?) => AdditionSettled(
          ref: ref,
          use: use,
          id: json['id'] as String?,
        ),
        _ => null,
      };
}

/// What a goal change marks a goal: `done`, `missed` or `obsolete`, as
/// [Goal.status] names them.
const goalChangeStatuses = ['done', 'missed', 'obsolete'];

/// A change a [Proposal] makes to a goal there is, when it's applied,
/// mirroring an item of `get_proposal`'s `goal_changes`: the goal
/// [goalId] -- its [title] and [path] now -- becomes [status] at [at],
/// from the notes [noteIds]. With [retryDeadline] (status `missed`), the
/// goal is missed and tried again by then: its history gains the miss,
/// with the deadline it missed, and it stays open, due by the new one --
/// made to fit as [retryFit] says, if the user chose. Decided by Claude,
/// or by the user once they changed it.
class ProposalGoalChange {
  const ProposalGoalChange({
    required this.goalId,
    required this.status,
    this.title,
    this.path = const [],
    this.at,
    this.noteIds = const [],
    this.retryDeadline,
    this.retryFit,
    this.decidedBy,
  });

  final String goalId;
  final String? title;

  /// Its parents' titles, outermost first.
  final List<String> path;

  /// One of [goalChangeStatuses].
  final String status;
  final DateTime? at;
  final List<String> noteIds;
  final String? retryDeadline;
  final DeadlineFit? retryFit;
  final DecidedBy? decidedBy;

  /// Its title, or, for a goal that's gone, its id.
  String get name => switch (title) {
    final t? when t.trim().isNotEmpty => t,
    _ => goalId,
  };

  /// Whether it misses the goal and tries it again.
  bool get retries => status == 'missed' && retryDeadline != null;

  static ProposalGoalChange? fromJson(Map<String, Object?> json) {
    final (goalId, status) = (json['goal_id'], json['status']);
    if (goalId is! String || status is! String) return null;
    return ProposalGoalChange(
      goalId: goalId,
      status: status,
      title: json['title'] as String?,
      path: [for (final p in json['path'] as List? ?? const []) '$p'],
      at: switch (json['at']) {
        final String at => DateTime.tryParse(at),
        _ => null,
      },
      noteIds: [for (final id in json['note_ids'] as List? ?? const []) '$id'],
      retryDeadline: json['retry_deadline'] as String?,
      retryFit: DeadlineFit.fromJson(json['retry_fit']),
      decidedBy: switch (json['decided_by']) {
        'claude' => DecidedBy.claude,
        'user' => DecidedBy.user,
        _ => null,
      },
    );
  }

  ProposalGoalChange copyWith({
    String? status,
    DateTime? at,
    String? Function()? retryDeadline,
    DeadlineFit? Function()? retryFit,
    DecidedBy? decidedBy,
  }) => ProposalGoalChange(
    goalId: goalId,
    status: status ?? this.status,
    title: title,
    path: path,
    at: at ?? this.at,
    noteIds: noteIds,
    retryDeadline: retryDeadline == null ? this.retryDeadline : retryDeadline(),
    retryFit: retryFit == null ? this.retryFit : retryFit(),
    decidedBy: decidedBy ?? this.decidedBy,
  );
}

/// How the user settled one of a proposal's goal changes.
enum GoalChangeUse {
  /// Made now, as one update of the goal.
  apply,

  /// The goal's left alone.
  drop,

  /// Kept in the proposal, with the user's status, time and retry
  /// deadline over Claude's -- or a change of the user's own, to a goal
  /// Claude didn't change.
  change;

  static GoalChangeUse? parse(Object? json) {
    for (final use in values) {
      if (use.name == json) return use;
    }
    return null;
  }
}

/// One of a proposal's goal changes the user settled, mirroring an item
/// of `get_proposal`'s `settled_goal_changes`: the goal [goalId]'s [use],
/// and, applied or changed, the [status], time, [retryDeadline] and
/// [retryFit] it was settled with.
class GoalChangeSettled {
  const GoalChangeSettled({
    required this.goalId,
    required this.use,
    this.status,
    this.at,
    this.retryDeadline,
    this.retryFit,
  });

  final String goalId;
  final GoalChangeUse use;
  final String? status;
  final DateTime? at;
  final String? retryDeadline;
  final DeadlineFit? retryFit;

  static GoalChangeSettled? fromJson(Map<String, Object?> json) =>
      switch ((json['goal_id'], GoalChangeUse.parse(json['use']))) {
        (final String goalId, final use?) => GoalChangeSettled(
          goalId: goalId,
          use: use,
          status: json['status'] as String?,
          at: switch (json['at']) {
            final String at => DateTime.tryParse(at),
            _ => null,
          },
          retryDeadline: json['retry_deadline'] as String?,
          retryFit: DeadlineFit.fromJson(json['retry_fit']),
        ),
        _ => null,
      };
}

/// What a [Proposal] does with one of its notes.
enum NoteUse {
  /// It sets an edge of an event, and isn't added to one.
  edge('edge'),

  /// Its text is added to an event's description.
  annotates('annotates'),

  /// It's left out.
  ignored('ignored'),

  /// It has no text, or no event to add it to.
  unused('unused');

  const NoteUse(this.json);

  /// As the server writes it.
  final String json;

  static NoteUse? parse(Object? json) {
    for (final use in values) {
      if (use.json == json) return use;
    }
    return null;
  }
}

/// A note in a [Proposal]'s window, and what the proposal does with it,
/// mirroring an item of `get_proposal`'s `notes`.
class ProposalNote {
  const ProposalNote({
    required this.id,
    required this.time,
    this.text,
    this.use = NoteUse.unused,
    this.eventId,
    this.edgeOf,
    this.decidedBy,
    this.anchors = const [],
    this.annotates,
    this.compacted = false,
  });

  /// `<timestamp>#<row>`.
  final String id;
  final DateTime time;
  final String? text;
  final NoteUse use;

  /// The event (id, or key) it's added to -- or, for an [NoteUse.edge],
  /// whose edge it sets.
  final String? eventId;

  /// The event (id, or key) whose start or end it sets, if it sets one,
  /// whether or not it's added to an event too. Annotating it without
  /// naming an event adds it to this one; nothing the user says of the
  /// note moves the edge.
  final String? edgeOf;

  /// Who said what it's for: none for a note just added where it falls.
  final DecidedBy? decidedBy;

  /// The event edges it sets, as the timeline says them, e.g. "start of
  /// Breakfast".
  final List<String> anchors;

  /// The summary of the event it's added to, as the timeline says it.
  final String? annotates;

  /// Whether an earlier compaction used it: the latest that did, before
  /// the proposal's window, there as context. It can't be changed.
  final bool compacted;

  /// Whether it's left out: added to no event.
  bool get ignored => use == NoteUse.ignored;

  ProposalNote copyWith({
    NoteUse? use,
    String? Function()? eventId,
    DecidedBy? Function()? decidedBy,
  }) => ProposalNote(
    id: id,
    time: time,
    text: text,
    use: use ?? this.use,
    eventId: eventId == null ? this.eventId : eventId(),
    edgeOf: edgeOf,
    decidedBy: decidedBy == null ? this.decidedBy : decidedBy(),
    anchors: anchors,
    annotates: annotates,
    compacted: compacted,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'timestamp': localIsoTimestamp(time),
    'description': text,
    'use': use.json,
    'event_id': eventId,
    'edge_of': edgeOf,
    'decided_by': decidedBy?.name,
  };

  /// [proposal]'s notes, by time, as `get_proposal` gives them: its
  /// `notes`, each saying what it's for, with how its `timeline` words
  /// the edges it sets; and, from the timeline, the latest note an
  /// earlier compaction used, there as context ([compacted]). From a
  /// server that doesn't say what each note is for, what the timeline
  /// says.
  static List<ProposalNote> allFrom(Map<String, dynamic> proposal) {
    DateTime? time(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;
    final timeline = {
      if (proposal['timeline'] case {'notes': final List notes})
        for (final n in notes.cast<Map>()) '${n['id']}': n,
    };
    ProposalNote? fromTimeline(String id, Map n) => switch (time(n['time'])) {
      final at? when n['compacted'] == true => ProposalNote(
        id: id,
        time: at,
        text: n['text'] as String?,
        compacted: true,
      ),
      final at? => ProposalNote(
        id: id,
        time: at,
        text: n['text'] as String?,
        use: n['ignored'] == true
            ? NoteUse.ignored
            : n['annotates'] != null
            ? NoteUse.annotates
            : (n['anchors'] as List? ?? []).isNotEmpty
            ? NoteUse.edge
            : NoteUse.unused,
        anchors: [for (final a in n['anchors'] as List? ?? []) '$a'],
        annotates: n['annotates'] as String?,
      ),
      _ => null,
    };
    final listed = (proposal['notes'] as List? ?? []).cast<Map>();
    // A server that doesn't say what each note is for: the timeline.
    final older = listed.isEmpty || !listed.any((n) => n.containsKey('use'));
    final notes = <ProposalNote>[
      if (older)
        for (final MapEntry(:key, :value) in timeline.entries)
          if (value['compacted'] != true) ?fromTimeline(key, value),
      if (!older)
        for (final n in listed)
          if (time(n['timestamp']) case final at?)
            if (timeline['${n['id']}']?['compacted'] != true)
              ProposalNote(
                id: '${n['id']}',
                time: at,
                text: n['description'] as String?,
                use: NoteUse.parse(n['use']) ?? NoteUse.unused,
                eventId: n['event_id'] as String?,
                edgeOf: n['edge_of'] as String?,
                decidedBy: switch (n['decided_by']) {
                  'claude' => DecidedBy.claude,
                  'user' => DecidedBy.user,
                  _ => null,
                },
                anchors: [
                  for (final a
                      in timeline['${n['id']}']?['anchors'] as List? ?? [])
                    '$a',
                ],
                annotates: timeline['${n['id']}']?['annotates'] as String?,
              ),
      for (final MapEntry(:key, :value) in timeline.entries)
        if (value['compacted'] == true) ?fromTimeline(key, value),
    ];
    // An old server's notes, with no timeline.
    if (notes.isEmpty && timeline.isEmpty) {
      for (final n in listed) {
        if (time(n['timestamp']) case final at?) {
          notes.add(
            ProposalNote(
              id: '${n['id']}',
              time: at,
              text: n['description'] as String?,
            ),
          );
        }
      }
    }
    return notes..sort((a, b) => a.time.compareTo(b.time));
  }
}

/// What confirming a [Proposal], or finishing one whose apply stopped,
/// came to, mirroring `confirm_proposal` and `finish_proposal`.
class ProposalOutcome {
  const ProposalOutcome({
    required this.status,
    this.message,
    this.proposal,
    this.warnings = const [],
  });

  final ProposalOutcomeStatus status;
  final String? message;

  /// The proposal as it is now: a new revision to confirm, if it was
  /// rechecked or rebuilt.
  final Proposal? proposal;

  /// What applying it left for the user: a goal change the goals refused,
  /// to make by hand if it still applies. The server adds them to the
  /// applied revision's own warnings ([Proposal.warnings]), so those it
  /// had before confirming are among them too.
  final List<String> warnings;

  factory ProposalOutcome.fromJson(Map<String, dynamic> json) {
    final proposal = switch (json['proposal']) {
      final Map p => Proposal.fromJson(p.cast<String, dynamic>()),
      _ => null,
    };
    return ProposalOutcome(
      status: switch (json['status']) {
        'rechecked' => ProposalOutcomeStatus.rechecked,
        'needs_claude' => ProposalOutcomeStatus.needsClaude,
        'rebuilt' => ProposalOutcomeStatus.rebuilt,
        'abandoned' => ProposalOutcomeStatus.abandoned,
        _ => ProposalOutcomeStatus.applied,
      },
      message: json['message'] as String?,
      proposal: proposal,
      warnings: switch (json['warnings']) {
        final List warnings => [for (final w in warnings) '$w'],
        _ => proposal?.warnings ?? const [],
      },
    );
  }

  /// [warnings] less those [before] -- the proposal as it was confirmed --
  /// already had: what applying it added.
  List<String> warningsSince(Proposal before) => [
    for (final w in warnings)
      if (!before.warnings.contains(w)) w,
  ];
}

enum ProposalOutcomeStatus {
  /// Applied: what happened is history now.
  applied,

  /// The calendar changed since it was planned: a new revision, to
  /// confirm again.
  rechecked,

  /// It can't be planned any more: handed to Claude, with a note of the
  /// server's.
  needsClaude,

  /// A write that can never succeed stopped its apply: a new revision,
  /// to confirm again.
  rebuilt,

  /// It had been given up.
  abandoned,
}
