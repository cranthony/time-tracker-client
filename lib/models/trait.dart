import '../widgets/durations.dart' show formatMinutes;
import 'facts.dart';
import 'scoring.dart';

/// A trait: how the user wants to be -- adventurous, thoughtful, present
/// -- each rated for each person (Self included) from its [parts]. None
/// is built in: every trait, and every part, is the user's to define.
/// Its score of a person's day combines its parts' scores as its
/// [scoring] says: by default, their mean.
class Trait {
  const Trait({
    this.id,
    required this.name,
    this.status = 'active',
    this.definition,
    this.techniques = const [],
    this.parts = const [],
    this.scoring,
    this.facts = const [],
    this.problems = const [],
    this.icon,
    this.serves,
    this.alsoServes = const [],
  });

  /// Made from its first name when it's created; it never changes.
  final String? id;
  final String name;

  /// One of [traitStatuses]' keys.
  final String status;
  final String? definition;

  /// The user's own ways of developing it, in order, each plain text
  /// ("Name the feeling I'm avoiding"); none from a server before them.
  final List<String> techniques;
  final List<Part> parts;

  /// How its parts' scores combine, their weights by part id; null for
  /// the plain mean.
  final Aggregation? scoring;

  /// What it keeps about each person it applies to, for its judgments:
  /// each person's summary of each, rewritten by compaction.
  final List<TraitFact> facts;

  /// Its fact [id], if it has one.
  TraitFact? fact(String id) => facts.where((f) => f.id == id).firstOrNull;

  /// What's wrong with it, as the server says, for one edited by hand:
  /// its bad parts aren't rated.
  final List<String> problems;

  /// Its icon: SVG markup in one colour, every fill and stroke
  /// `currentColor` or `none`, tinted where it's shown ([TraitIcon]);
  /// null for none. See [traitIconProblem].
  final String? icon;

  /// The goal it serves: why the user wants to be so -- often an ongoing
  /// goal.
  final String? serves;

  /// The other goals it also serves, besides [serves], by id.
  final List<String> alsoServes;

  factory Trait.fromJson(Map<String, dynamic> json) => Trait(
    id: json['id'] as String?,
    name: json['name'] as String? ?? '',
    status: json['status'] as String? ?? 'active',
    definition: json['definition'] as String?,
    techniques: [
      for (final t in json['techniques'] as List? ?? const [])
        if (t is String && t.trim().isNotEmpty) t,
    ],
    parts: [
      for (final part in json['parts'] as List? ?? const [])
        if (part is Map) Map<String, Object?>.unmodifiable(part.cast()),
    ],
    scoring: Aggregation.fromJson(json['scoring']),
    facts: [
      for (final fact in json['facts'] as List? ?? const [])
        if (fact is Map) TraitFact.fromJson(fact.cast()),
    ],
    problems: [for (final p in json['problems'] as List? ?? const []) '$p'],
    icon: switch (json['icon']) {
      final String svg when svg.trim().isNotEmpty => svg,
      _ => null,
    },
    serves: switch (json['serves']) {
      final String id when id.trim().isNotEmpty => id,
      _ => null,
    },
    alsoServes: [
      for (final g in json['also_serves'] as List? ?? const [])
        if (g is String && g.isNotEmpty) g,
    ],
  );

  /// As `create_trait` and `update_trait` take it.
  Map<String, Object?> toJson() => {
    'id': ?id,
    'name': name,
    'status': status,
    'definition': ?definition,
    if (techniques.isNotEmpty) 'techniques': techniques,
    'parts': parts,
    'scoring': ?scoring?.toJson(),
    'facts': [for (final fact in facts) fact.toJson()],
    'icon': ?icon,
    'serves': ?serves,
    if (alsoServes.isNotEmpty) 'also_serves': alsoServes,
  };
}

/// One of a trait's facts: what it keeps about each person it applies
/// to, for its judgments -- each person's summary of it, which compaction
/// rewrites whole when an event's notes show something new, logging what
/// changed on the event. A judgment part names it as `fact:<id>`
/// ([judgmentName]).
class TraitFact {
  const TraitFact({
    required this.id,
    required this.name,
    required this.summaryPrompt,
    this.logPrompt,
  });

  /// Made from its name when it's added ([newFactId]); it never changes.
  final String id;
  final String name;

  /// What its summary of a person keeps, and how: what Claude is told.
  final String summaryPrompt;

  /// What's worth logging when a summary changes, if it says.
  final String? logPrompt;

  /// How a judgment part names it.
  String get judgmentName => '$traitFactPrefix$id';

  factory TraitFact.fromJson(Map<String, dynamic> json) => TraitFact(
    id: json['id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    summaryPrompt: json['summary_prompt'] as String? ?? '',
    logPrompt: switch (json['log_prompt']) {
      final String text when text.trim().isNotEmpty => text,
      _ => null,
    },
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'summary_prompt': summaryPrompt,
    'log_prompt': ?logPrompt,
  };
}

/// What a judgment part names a trait's fact by, before its id.
const traitFactPrefix = 'fact:';

/// The id of the trait fact a judgment fact names (`fact:<id>`), if it
/// names one.
String? traitFactId(String name) =>
    name.startsWith(traitFactPrefix) && name.length > traitFactPrefix.length
    ? name.substring(traitFactPrefix.length)
    : null;

/// An id for a new fact named [name], as the server makes one: its name
/// in lowercase, words joined by "_", and none of [taken].
String newFactId(String name, Iterable<String> taken) {
  final words = name
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '_')
      .replaceAll(RegExp(r'^_+|_+$'), '');
  var base = words.length > 27 ? words.substring(0, 27) : words;
  base = base.replaceAll(RegExp(r'_+$'), '');
  if (base.isEmpty) base = 'fact';
  var id = base;
  for (var n = 2; taken.contains(id); n++) {
    id = '${base}_$n';
  }
  return id;
}

/// A judgment fact's label: a trait fact's name, from [facts] (its
/// trait's), or a built-in one's ([judgmentFacts]).
String judgmentFactLabel(String name, [List<TraitFact> facts = const []]) {
  if (traitFactId(name) case final id?) {
    return facts.where((f) => f.id == id).firstOrNull?.name ?? id;
  }
  return judgmentFacts[name]?.label ?? name;
}

/// One part of a trait: `{"id": ..., "kind": ..., ...}`, the fields its
/// kind takes ([partKinds]). Its id is the server's, made when it's added
/// and never changed: its judgments and weight are kept under it, so a
/// part keeps it as it's edited, and a new one has none until it's saved.
typedef Part = Map<String, Object?>;

/// The statuses a trait can have, as the server names them, and as the app
/// shows them.
const traitStatuses = {
  'active': 'Active',
  'off': 'Off',
  'archived': 'Archived',
};

/// A part kind's name, what it rates, and its plain fields: (field,
/// label, whether it's required, its default as shown). A judgment's
/// ratings and facts, and every part's engagement type, are edited apart
/// from these.
typedef PartKind = ({
  String label,
  String hint,
  List<({String field, String label, bool required, String? hint})> fields,
});

/// The action (or action group) a part counts, if it names one.
const _action = (
  field: 'action',
  label: 'Action',
  required: false,
  hint: 'any',
);

/// The part fields that are text, not numbers.
const textFields = {'rubric', 'noun', 'action', 'from', 'to', 'measure'};

/// The kinds of part, as the server names them (its utilities/traits.py's
/// PART_KINDS), each with the fields the app edits.
const partKinds = <String, PartKind>{
  'judgment': (
    label: 'Judgment',
    hint:
        'Claude rates each event against a rubric, on a scale you define, '
        'from the facts it names; the part scores the mean rating as a '
        'share of the top one.',
    fields: [(field: 'rubric', label: 'Rubric', required: true, hint: null)],
  ),
  'count': (
    label: 'Number of events',
    hint:
        'How many events there were, against a target: with an action, '
        'only events of it -- a cadence, like a call every week.',
    fields: [
      _action,
      (field: 'target', label: 'Target', required: true, hint: null),
      (
        field: 'interval_days',
        label: 'Over, in days',
        required: false,
        hint: '30',
      ),
      (field: 'noun', label: "What's counted", required: false, hint: 'events'),
      // Edited as how long it fades over, after the interval
      // (see fadeDays).
      (
        field: 'zero_at_days',
        label: 'Fade, in days',
        required: false,
        hint: null,
      ),
    ],
  ),
  'duration': (
    label: 'Time spent',
    hint: 'Time spent at events, against a target: with an action, only its.',
    fields: [
      _action,
      (
        field: 'target_min',
        // Kept in minutes; shown, and entered, in hours and minutes.
        label: 'Target time',
        required: true,
        hint: null,
      ),
      (
        field: 'interval_days',
        label: 'Over, in days',
        required: false,
        hint: '30',
      ),
      // Edited as how long it fades over, after the interval
      // (see fadeDays).
      (
        field: 'zero_at_days',
        label: 'Fade, in days',
        required: false,
        hint: null,
      ),
    ],
  ),
  'continuity': (
    label: 'Continuity',
    hint:
        'The last event was recent, and the next is planned soon: 100 for '
        'both, 50 for one, 0 for neither.',
    fields: [
      _action,
      (
        field: 'last_within_days',
        label: 'Last within, days',
        required: false,
        hint: '14',
      ),
      (
        field: 'next_within_days',
        label: 'Next within, days',
        required: false,
        hint: '14',
      ),
    ],
  ),
  'follow_through': (
    label: 'Follow-through',
    hint: 'Cancelled events cost points; kept ones win them back.',
    fields: [
      _action,
      (
        field: 'penalty',
        label: 'Lost per cancellation',
        required: false,
        hint: '25',
      ),
      (
        field: 'recovery',
        label: 'Won back per day kept',
        required: false,
        hint: '25',
      ),
      (
        field: 'look_back_days',
        label: 'Over, in days',
        required: false,
        hint: '30',
      ),
    ],
  ),
  'spacing': (
    label: 'Spacing',
    hint:
        'Often enough through the day: each event of the action winds a '
        'clock back to the longest gap; exceptions, like sleep, stop it, '
        'and can set it to a time left after them. Each day scores the '
        "share of its time the clock hadn't run out.",
    fields: [
      (field: 'action', label: 'Action', required: true, hint: null),
      (
        field: 'max_gap_hours',
        label: 'Longest gap, in hours',
        required: true,
        hint: null,
      ),
    ],
  ),
  'schedule': (
    label: 'Schedule',
    hint:
        "When it happens: each day it's on, by its window -- an event of the "
        'action starting in it, one ending in it, or how much of it they '
        'cover, less any slack. The part scores the mean of those days over '
        'its last days.',
    fields: [
      (field: 'action', label: 'Action', required: true, hint: null),
      (field: 'from', label: 'From', required: true, hint: null),
      (field: 'to', label: 'To', required: true, hint: null),
      (field: 'measure', label: 'Measure', required: true, hint: null),
      (
        field: 'window_days',
        label: 'Over, in days',
        required: false,
        hint: '$defaultScheduleWindowDays',
      ),
      // Kept in minutes; shown, and entered, in hours and minutes. Only
      // for what's covered.
      (field: 'slack_minutes', label: 'Slack', required: false, hint: '0'),
    ],
  ),
};

/// What a schedule part scores a day it's on by, as the server names
/// them, and as the app shows them.
const scheduleMeasures = {
  'starts': 'Starts in it',
  'ends': 'Ends in it',
  'covered': 'Covers it',
};

/// The days a schedule part can be on, as the server names them, Monday
/// first, with [DateTime.weekday]'s numbers.
const scheduleWeekdays = {
  'mon': 1,
  'tue': 2,
  'wed': 3,
  'thu': 4,
  'fri': 5,
  'sat': 6,
  'sun': 7,
};

/// How many days back a schedule part looks unless it says.
const defaultScheduleWindowDays = 7;

/// The minutes after midnight of [value], "HH:MM"; null if it isn't one.
int? scheduleMinutes(Object? value) {
  if (value is! String) return null;
  final match = RegExp(r'^(\d\d):(\d\d)$').firstMatch(value);
  if (match == null) return null;
  final (h, m) = (int.parse(match[1]!), int.parse(match[2]!));
  return h < 24 && m < 60 ? h * 60 + m : null;
}

/// [minutes] after midnight as a schedule part keeps them: "06:30".
String scheduleTime(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
    '${(minutes % 60).toString().padLeft(2, '0')}';

/// A schedule part's window's length, in minutes: to [to] from [from],
/// across midnight if it's before it.
int scheduleLength(int from, int to) => (to - from) % (24 * 60);

/// The days [part] (a schedule's) is on, by [DateTime.weekday]: every day
/// without its own.
Set<int> scheduleDays(Part part) => switch (part['days']) {
  final List days => {for (final d in days) ?scheduleWeekdays[d]},
  _ => {...scheduleWeekdays.values},
};

/// A spacing part's exception: [actions] whose events stop its clock,
/// and the hours left on it after one, if it sets them.
typedef SpacingException = ({List<String> actions, num? resetHours});

/// [part]'s exceptions, as far as they're well formed.
List<SpacingException> spacingExceptions(Part part) => [
  for (final e in part['exceptions'] as List? ?? const [])
    if (e case {'actions': final List actions})
      (
        actions: [for (final a in actions) '$a'],
        resetHours: switch (e['reset_hours']) {
          final num n => n,
          _ => null,
        },
      ),
];

/// [exceptions] as a spacing part keeps them.
List<Map<String, Object>> spacingExceptionsJson(
  List<SpacingException> exceptions,
) => [
  for (final e in exceptions)
    {'actions': e.actions, 'reset_hours': ?e.resetHours},
];

/// A part's `engagement_type`, as the server names them, and as the app
/// shows them: the events a person was at with the user (the default), or
/// those the user did for them while they weren't there.
const engagementTypes = {'with': 'With them', 'for': 'For them'};

/// What a judgment fact shows Claude about an event: its label, what it
/// is, and whether it looks back over a number of days.
typedef JudgmentFact = ({String label, String hint, bool lookback});

/// The facts any judgment can be made from, as the server names them (its
/// stores/traits.rs's FACTS); a trait's own facts are named `fact:<id>`
/// ([TraitFact.judgmentName]).
const judgmentFacts = <String, JudgmentFact>{
  'action': (
    label: 'Action',
    hint: 'What was done at the event',
    lookback: false,
  ),
  'action_history': (
    label: 'Action history',
    hint: "What's been done with them before",
    lookback: true,
  ),
  'location': (label: 'Location', hint: 'Where the event was', lookback: false),
  'location_history': (
    label: 'Location history',
    hint: "Where you've been with them before",
    lookback: true,
  ),
  'general_notes': (
    label: 'General notes',
    hint: "The event's own notes",
    lookback: false,
  ),
};

/// How far a history fact looks back unless it says.
const defaultLookbackDays = 30;

/// A judgment's rating scale: each rating, lowest first, and what it
/// means.
typedef JudgmentRating = ({int score, String label});

/// [part]'s rating scale, lowest first: its `ratings`, {"0": "...", ...}.
List<JudgmentRating> judgmentRatings(Part part) => [
  if (part['ratings'] case final Map ratings)
    for (final MapEntry(:key, :value) in ratings.entries)
      if (value is String && int.tryParse('$key') != null)
        (score: int.parse('$key'), label: value),
]..sort((a, b) => a.score.compareTo(b.score));

/// [part]'s facts, as `{name: lookback days}`: null for one that doesn't
/// look back.
Map<String, int?> judgmentFactsOf(Part part) {
  final facts = <String, int?>{};
  for (final fact in part['facts'] as List? ?? const []) {
    final name = _factName(fact);
    if (name == null) continue;
    facts[name] = judgmentFacts[name]?.lookback ?? false
        ? switch (fact) {
            {'lookback_days': final num days} => days.round(),
            _ => defaultLookbackDays,
          }
        : null;
  }
  return facts;
}

/// A fact's name: it's given as one, or as {"fact": name, ...}.
String? _factName(Object? fact) => switch (fact) {
  final String name => name,
  {'fact': final String name} => name,
  _ => null,
};

/// [ratings] as a judgment keeps them.
Map<String, String> judgmentRatingsJson(List<JudgmentRating> ratings) => {
  for (final r in ratings) '${r.score}': r.label,
};

/// [facts] as a judgment keeps them: a name, or with its lookback.
List<Object> judgmentFactsJson(Map<String, int?> facts) => [
  for (final MapEntry(:key, :value) in facts.entries)
    value == null ? key : {'fact': key, 'lookback_days': value},
];

/// What's wrong with [trait], in a sentence, or null if it's fine: the
/// checks the server's `trait_problems` makes, so the editor can say so
/// before saving (the server refuses it anyway, saying why).
String? traitProblem(Trait trait) {
  if (trait.name.trim().isEmpty) return 'Give it a name.';
  if (trait.name.length > 50) return 'Its name can be at most 50 characters.';
  if (!traitStatuses.containsKey(trait.status)) return 'Pick a status.';
  if (factsProblem(trait.facts) case final problem?) return problem;
  if (trait.parts.isEmpty) return 'Give it at least one part.';
  return partsProblem(
    trait.parts,
    factIds: [for (final fact in trait.facts) fact.id],
  );
}

/// What's wrong with the first bad fact of [facts], or null if they're
/// fine: each named, its name its own, with a summary prompt.
String? factsProblem(List<TraitFact> facts) {
  final names = <String>{};
  for (final (i, fact) in facts.indexed) {
    final name = fact.name.trim();
    if (name.isEmpty) return 'Fact ${i + 1}: give it a name.';
    if (name.length > 50) {
      return 'Fact ${i + 1}: its name can be at most 50 characters.';
    }
    if (!names.add(name.toLowerCase())) {
      return 'Two facts are named "$name".';
    }
    if (fact.summaryPrompt.trim().isEmpty) {
      return 'Fact ${i + 1}: say what its summary keeps.';
    }
  }
  return null;
}

/// What's wrong with the first bad part of [parts], or null if they're
/// fine; with [factIds], each trait fact a judgment names must be one of
/// them (its trait's).
String? partsProblem(List<Part> parts, {List<String>? factIds}) {
  for (final (i, part) in parts.indexed) {
    if (partProblem(part, factIds: factIds) case final problem?) {
      return 'Part ${i + 1}: $problem';
    }
  }
  return null;
}

/// What's wrong with [part], in a sentence, or null if it's fine: the
/// checks the server's `part_problems` makes. With [factIds], each trait
/// fact it names must be one of them.
String? partProblem(Part part, {List<String>? factIds}) {
  final kind = partKinds[part['kind']];
  if (kind == null) return 'pick a kind.';
  bool positive(Object? n) => n is num && n > 0;
  final engagement = part['engagement_type'];
  if (engagement != null && !engagementTypes.containsKey(engagement)) {
    return 'pick whether it reads events with them or for them.';
  }
  for (final field in kind.fields) {
    final value = part[field.field];
    if (value == null) {
      if (field.required) return '${field.label.toLowerCase()} is needed.';
      continue;
    }
    switch (field.field) {
      case 'rubric' || 'noun' || 'action':
        if (value is! String || value.trim().isEmpty) {
          return '${field.label.toLowerCase()} must be some text.';
        }
      case 'from' || 'to':
        if (scheduleMinutes(value) == null) {
          return '${field.label.toLowerCase()} must be a time of day.';
        }
      case 'measure':
        if (!scheduleMeasures.containsKey(value)) {
          return 'pick what it measures.';
        }
      case 'slack_minutes':
        if (value is! num || value < 0) {
          return 'its slack must be 0 or more.';
        }
      case 'penalty' || 'recovery':
        if (value is! num || value < 0 || value > 100) {
          return '${field.label.toLowerCase()} must be from 0 to 100.';
        }
      default:
        if (!positive(value)) {
          return '${field.label.toLowerCase()} must be above 0.';
        }
    }
  }
  if (part['kind'] == 'judgment') {
    // The editor sends its ratings as a list when two share a score.
    final raw = part['ratings'];
    if (raw is List) return 'each rating needs a score of its own.';
    if (raw is! Map || raw.keys.any((k) => int.tryParse('$k') == null)) {
      return 'each rating needs a whole-number score, from 0.';
    }
    final ratings = judgmentRatings(part);
    if (ratings.any((r) => r.score < 0)) {
      return 'each rating needs a whole-number score, from 0.';
    }
    if (ratings.length < 2) return 'give it at least two ratings.';
    if (ratings.any((r) => r.label.trim().isEmpty)) {
      return 'say what each rating means.';
    }
    if (part['neutral'] case final neutral?
        when !ratings.any((r) => r.score == neutral)) {
      return 'its neutral rating must be one of its ratings.';
    }
    final facts = part['facts'] as List? ?? const [];
    if (facts.isEmpty) return 'pick at least one fact to judge by.';
    final names = judgmentFactsOf(part);
    for (final name in names.keys) {
      if (judgmentFacts.containsKey(name)) continue;
      final id = traitFactId(name);
      if (id == null) return "it has a fact the app doesn't know.";
      if (factIds != null && !factIds.contains(id)) {
        return "it's judged from a fact its trait doesn't have.";
      }
    }
    for (final fact in facts) {
      final days = fact is Map ? fact['lookback_days'] : null;
      if (days != null && (days is! int || days < 1)) {
        return 'a lookback must be a whole number of days, 1 or more.';
      }
    }
    if (part['scoring'] case final scoring?) {
      if (judgmentScoringProblem(scoring) case final problem?) return problem;
    }
  }
  if (part['kind'] == 'spacing') {
    final exceptions = part['exceptions'];
    if (exceptions != null && exceptions is! List) {
      return 'its exceptions must be a list.';
    }
    for (final e in exceptions as List? ?? const []) {
      if (e is! Map ||
          e['actions'] is! List ||
          (e['actions'] as List).isEmpty ||
          (e['actions'] as List).any((a) => a is! String || a.isEmpty)) {
        return 'each exception needs an action.';
      }
      final reset = e['reset_hours'];
      if (reset != null && (reset is! num || reset < 0)) {
        return "an exception's time left must be 0 hours or more.";
      }
    }
  }
  if (part['kind'] == 'schedule') {
    final from = scheduleMinutes(part['from'])!;
    final to = scheduleMinutes(part['to'])!;
    if (from == to) return 'its window must end at another time.';
    final days = part['days'];
    if (days != null &&
        (days is! List ||
            days.isEmpty ||
            days.any((d) => !scheduleWeekdays.containsKey(d)) ||
            days.toSet().length != days.length)) {
      return 'pick the days it is on.';
    }
    if (part['slack_minutes'] case final num slack) {
      if (part['measure'] != 'covered') {
        return 'only what it covers can have slack.';
      }
      if (slack >= scheduleLength(from, to)) {
        return 'its slack must be shorter than its window.';
      }
    }
  }
  final zeroAt = part['zero_at_days'];
  if (zeroAt is num && zeroAt <= ((part['interval_days'] as num?) ?? 30)) {
    return 'it must fade over more than 0 days.';
  }
  return null;
}

/// How many days a count or duration part with `zero_at_days` fades over
/// once it's short of its target: from 100 when it was last met to 0
/// that many days later -- its `zero_at_days` less its interval. Null
/// without one: short of its target, it scores in proportion.
num? fadeDays(Part part) {
  final zeroAt = part['zero_at_days'];
  if (zeroAt is! num) return null;
  final interval = part['interval_days'];
  return zeroAt - (interval is num ? interval : 30);
}

/// [part] in a line: "Judgment: Was this activity or place new? (0-3,
/// with them)", "Call every 7 days", "Continuity: last within 7 days,
/// next within 7". [actionNames] names the action a part counts.
String describePart(Part part, [Map<String?, String> actionNames = const {}]) {
  String days(Object? n) => n == 1 ? 'day' : '$n days';
  final target = part['target'] ?? 1;
  final action = switch (part['action']) {
    final String id => (actionNames[id] ?? id).toLowerCase(),
    _ => null,
  };
  final engagement = part['engagement_type'] == 'for'
      ? 'for them'
      : 'with them';
  final fading = switch (fadeDays(part)) {
    final fade? => () {
      final n = fade == fade.roundToDouble() ? fade.round() : fade;
      return '(no partial credit; fades over $n day${n == 1 ? '' : 's'})';
    }(),
    null => null,
  };
  return switch (part['kind']) {
    'judgment' => () {
      final ratings = judgmentRatings(part);
      final scale = ratings.isEmpty
          ? ''
          : '${ratings.first.score}-${ratings.last.score}, ';
      return 'Judgment: ${part['rubric'] ?? ''} ($scale$engagement)';
    }(),
    'count' => [
      '${target == 1 ? '' : '$target × '}${action ?? 'any event'}',
      'every ${days(part['interval_days'] ?? 30)}',
      ?fading,
    ].join(' '),
    'duration' => [
      '${switch (part['target_min']) {
        final num minutes => formatMinutes(minutes),
        final other => '$other',
      }} of ${action ?? 'events'}',
      'every ${days(part['interval_days'] ?? 30)}',
      ?fading,
    ].join(' '),
    'continuity' =>
      'Continuity${action == null ? '' : ' of $action'}: last within '
          '${days(part['last_within_days'] ?? 14)}, next within '
          '${days(part['next_within_days'] ?? 14)}',
    'schedule' => () {
      final picked = scheduleDays(part);
      final on = picked.length == 7
          ? 'every day'
          : [
              for (final MapEntry(:key, :value) in scheduleWeekdays.entries)
                if (picked.contains(value))
                  '${key[0].toUpperCase()}${key.substring(1)}',
            ].join(', ');
      final how = switch (part['measure']) {
        'starts' => 'starting',
        'ends' => 'ending',
        _ => 'covering',
      };
      final slack = switch (part['slack_minutes']) {
        final num m when m > 0 => ', ${formatMinutes(m)} slack',
        _ => '',
      };
      return '${action ?? 'Events'} $how ${part['from']}–${part['to']}, '
          '$on (over ${days(part['window_days'] ?? defaultScheduleWindowDays)}$slack)';
    }(),
    'spacing' => [
      'At most ${part['max_gap_hours']} hours between '
          '${action ?? 'events'}',
      for (final e in spacingExceptions(part))
        '(${e.actions.map((a) => (actionNames[a] ?? a).toLowerCase()).join(', ')} '
            '${e.resetHours == null ? 'aside' : 'aside, then ${e.resetHours} hours left'})',
    ].join(' '),
    final kind => partKinds[kind]?.label ?? '$kind',
  };
}

/// One trait's score of one day: the mean of its scores across the people
/// rated by it.
class TraitDay {
  const TraitDay({
    required this.traitId,
    required this.name,
    required this.day,
    required this.score,
    this.people = const {},
  });

  final String traitId;
  final String name;

  /// e.g. "2026-10-01".
  final String day;
  final int score;

  /// Each person's score of it, by person id.
  final Map<String, int> people;
}

/// How a person's traits rate one day, part by part (see
/// models/trait_scores.dart).
class TraitsRating {
  const TraitsRating({
    this.rating,
    this.explanation,
    this.traits = const [],
    this.leftOut = const [],
    this.day,
  });

  /// 0-100; null for a skip.
  final int? rating;
  final String? explanation;
  final List<TraitScore> traits;

  /// Traits that aren't rated for them: off, archived, or weighed 0.
  final List<String> leftOut;
  final String? day;
}

class TraitScore {
  const TraitScore({
    required this.traitId,
    required this.name,
    this.weight = 1,
    this.score,
    this.parts = const [],
  });

  final String traitId;
  final String name;
  final num weight;

  /// Null if no part had anything to rate it by.
  final int? score;
  final List<PartScore> parts;
}

class PartScore {
  const PartScore({
    required this.key,
    required this.kind,
    this.weight = 1,
    this.score,
    this.said = '',
    this.eventIds = const [],
    this.rubric,
    this.judgments = const [],
  });

  /// Its name within its trait: its kind, or "kind#2".
  final String key;
  final String kind;
  final num weight;

  /// Null when there's nothing to rate it by.
  final int? score;

  /// How it was reached, in a line.
  final String said;

  /// The events behind it.
  final List<String> eventIds;

  /// A judgment's rubric.
  final String? rubric;

  /// A judgment's ratings of each event behind it, as Claude made them.
  final List<Judgment> judgments;
}

/// One action or location in a person's history digest.
class DigestEntry {
  const DigestEntry({
    required this.label,
    required this.count,
    required this.first,
    required this.last,
  });

  final String label;
  final int count;

  /// e.g. "2026-04-10".
  final String first;
  final String last;
}

/// A person's history: the actions done and locations of the events
/// with or for them, with how often and when, and the events themselves
/// -- worked out from the events (see models/trait_scores.dart).
class PersonDigest {
  const PersonDigest({
    required this.personId,
    this.windowDays = 180,
    this.eventsCounted = 0,
    this.actions = const [],
    this.locations = const [],
    this.events = const [],
  });

  final String personId;
  final int windowDays;
  final int eventsCounted;
  final List<DigestEntry> actions;
  final List<DigestEntry> locations;

  /// Its events, oldest first, as the server sent them (each a
  /// `PublicEvent`, with its `facts` and `judgments`).
  final List<Map<String, dynamic>> events;
}
