import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/facts.dart';
import '../models/goal.dart';
import '../models/goal_changes.dart';
import '../services/plan_memory.dart';
import 'color_picker.dart';
import 'duration_field.dart';
import 'edit_page.dart';
import 'event_description.dart';
import 'goal_color.dart';
import 'goal_fields.dart';
import 'goal_icon.dart';
import 'goal_starts.dart';
import 'hotkeys.dart';
import 'text_editor.dart';
import 'picker_sheet.dart';
import 'serves_field.dart';
import 'tree_picker.dart';

/// Adds a goal (with no [goal]) under [parent] (the top level, if null),
/// or edits [goal], on a page of its own: its title, status, deadline (a
/// date, and a time if wanted -- or, for a sub-goal, its parent's, or
/// some days or weeks before it, following it), priority (its own, or
/// its parent's, inherited), expected time, whether
/// its parent needs it, its description and definition of done (plain
/// text, Markdown or HTML, in [showTextEditor]), the hints for telling
/// its events, and the people it's done with and for (picked as an event's are) -- laid out, and
/// its bar titled, as the goal's page has them ([GoalField],
/// [GoalBarTitle]). A new one
/// starts active, or inactive if chosen; an active one needs a deadline.
/// Its deadline can instead be measured from its start, or another goal's
/// deadline; and an inactive one can wait to be activated ("Starts":
/// [GoalStartsEditor]). A new one can start with [status], [activateWhen]
/// and [deadlineRule] -- the next goal in a chain, say. An [ongoing] one
/// -- a why that never ends -- has no deadline and never waits, and
/// can't be done or missed; one can be made so, or not, here. Besides
/// its parent, it can also serve other goals ([ServesField]).
/// Saving is off while the change breaks a rule (see [planned]) against
/// [goals], every goal there is, saying which -- a change of status
/// checked with what it takes ([editing]). A new one starts with [title]
/// and [deadline], [description] and [priority], and the people and
/// circles it's done with ([withWhom]) and for ([forWhom]), if they're
/// given -- from the New goal sheet, say.
/// Gives a new goal's fields, or an edit's changes (a null clearing a
/// field) -- null if nothing's saved.
Future<Map<String, Object?>?> showGoalEditor(
  BuildContext context, {
  Goal? goal,
  Goal? parent,
  required List<Goal> goals,
  String? title,
  String? deadline,
  String? description,
  TextFormat? descriptionFormat,
  int? priority,
  List<Named> withWhom = const [],
  List<Named> forWhom = const [],
  String? status,
  Map<String, Object?>? activateWhen,
  Map<String, Object?>? deadlineRule,
  bool ongoing = false,
  DateTime Function() now = DateTime.now,
}) => Navigator.of(context).push<Map<String, Object?>>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => GoalEditorPage(
      goal: goal,
      parent: parent ?? GoalTree(goals)[goal?.parentId],
      goals: goals,
      title: title,
      deadline: deadline,
      description: description,
      descriptionFormat: descriptionFormat,
      priority: priority,
      withWhom: withWhom,
      forWhom: forWhom,
      status: status,
      activateWhen: activateWhen,
      deadlineRule: deadlineRule,
      ongoing: ongoing,
      now: now,
    ),
  ),
);

class GoalEditorPage extends StatefulWidget {
  /// How long, after D or S, a second key goes with it: D, then E, say.
  static const chordWindow = Duration(seconds: 1);

  const GoalEditorPage({
    super.key,
    this.goal,
    this.parent,
    required this.goals,
    this.title,
    this.deadline,
    this.description,
    this.descriptionFormat,
    this.priority,
    this.withWhom = const [],
    this.forWhom = const [],
    this.status,
    this.activateWhen,
    this.deadlineRule,
    this.ongoing = false,
    this.now = DateTime.now,
  });

  final Goal? goal;
  final Goal? parent;
  final List<Goal> goals;

  /// A new goal's, to begin with.
  final String? title;
  final String? deadline;
  final String? description;
  final TextFormat? descriptionFormat;
  final int? priority;

  /// A new goal's people and circles, to begin with: who it's done with,
  /// and for.
  final List<Named> withWhom;
  final List<Named> forWhom;

  /// A new goal's status, what it waits for, and what its deadline is
  /// measured from, to begin with.
  final String? status;
  final Map<String, Object?>? activateWhen;
  final Map<String, Object?>? deadlineRule;

  /// Whether a new goal starts ongoing.
  final bool ongoing;
  final DateTime Function() now;

  @override
  State<GoalEditorPage> createState() => _GoalEditorPageState();
}

class _GoalEditorPageState extends State<GoalEditorPage> {
  Goal? get _goal => widget.goal;

  late final _title = TextEditingController(
    text: _goal?.title ?? widget.title ?? '',
  );
  late final _hints = TextEditingController(
    text: _goal?.attributionHints ?? '',
  );
  late final _minutes = TextEditingController(
    text: _goal?.expectedMinutes?.toString() ?? '',
  );
  late String? _deadline = _goal?.deadline ?? widget.deadline;
  late final _offset = TextEditingController(
    text: _goal?.deadlineOffsetMinutes?.toString() ?? '',
  );

  /// How many times a chip has set [_offset].
  var _offsetPicks = 0;

  late final Map<String, Object?>? _rule =
      _goal?.deadlineRule ?? widget.deadlineRule;

  /// What its deadline is measured from.
  late _DeadlineFrom _from = switch (_rule) {
    {'after_start': _} => _DeadlineFrom.start,
    {'after_goal': _} => _DeadlineFrom.goal,
    _ when widget.parent != null && (_goal?.followsParent ?? false) =>
      _DeadlineFrom.parent,
    _ => _DeadlineFrom.date,
  };

  bool get _follows => _from == _DeadlineFrom.parent;

  /// How long after its start, or the other goal's deadline, it's due, in
  /// minutes; and how many times a chip has set it.
  late final _after = TextEditingController(
    text: switch (_rule?['after_start'] ?? _rule?['after_goal']) {
      {'days': final num d} => '${d.toInt() * Duration.minutesPerDay}',
      {'minutes': final num m} => '${m.toInt()}',
      _ => '${7 * Duration.minutesPerDay}',
    },
  );
  var _afterPicks = 0;

  /// The goal whose deadline it's measured from, after it.
  late String? _afterGoal = switch (_rule) {
    {'after_goal': {'id': final String id}} => id,
    _ => null,
  };

  /// What it waits for before it's activated.
  late Map<String, Object?>? _activateWhen =
      _goal?.activateWhen ?? widget.activateWhen;
  late String _status = _goal?.status ?? widget.status ?? 'active';
  late bool _required = _goal?.required ?? false;
  late int? _priority = _goal?.priority ?? widget.priority;
  late String? _color = _goal?.backgroundColor;
  late String? _description = _goal?.description ?? widget.description;
  late TextFormat? _descriptionFormat =
      _goal?.descriptionFormat ?? widget.descriptionFormat;
  late String? _definitionOfDone = _goal?.definitionOfDone;
  late TextFormat? _definitionOfDoneFormat = _goal?.definitionOfDoneFormat;
  late List<Named> _with = [...(_goal?.withWhom ?? widget.withWhom)];
  late List<Named> _for = [...(_goal?.forWhom ?? widget.forWhom)];

  /// Whether it's ongoing: a why with no deadline, never done or missed.
  late bool _ongoing = _goal?.ongoing ?? widget.ongoing;

  /// The other goals it also serves, besides its parent.
  late List<String> _alsoServes = [...?_goal?.alsoServes];

  /// Whether it can be ongoing: not a habit's goal for a period, and
  /// under an ongoing parent, if any.
  bool get _canBeOngoing =>
      _goal?.habitId == null && (widget.parent?.ongoing ?? true);

  /// Each section's, for J and K to highlight and letters to go to.
  final _sections = {
    for (final s in _Section.values)
      s: FocusNode(debugLabel: 'Goal ${s.name}', skipTraversal: true),
  };

  /// The Starts section's "From a day…" chip's, for S, S to press.
  final _startsDay = FocusNode(debugLabel: 'Starts from a day');

  /// The first key of two pressed -- D, say, for D then E -- while the
  /// second's waited for ([GoalEditorPage.chordWindow]); and what's
  /// said meanwhile, of what the second can be.
  String? _chord;
  String? _chordSaid;
  Timer? _chordTimer;

  @override
  void dispose() {
    _chordTimer?.cancel();
    for (final node in _sections.values) {
      node.dispose();
    }
    _startsDay.dispose();
    _title.dispose();
    _hints.dispose();
    _minutes.dispose();
    _offset.dispose();
    _after.dispose();
    super.dispose();
  }

  String? _text(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  int? get _expected => switch (num.tryParse(_minutes.text.trim())) {
    final m? when m > 0 => m.round(),
    _ => null,
  };

  /// How long before its parent's its deadline is, following it: none if
  /// it doesn't, or what's typed isn't a length of time.
  int? get _offsetMinutes => !_follows
      ? null
      : _offset.text.trim().isEmpty
      ? 0
      : switch (num.tryParse(_offset.text.trim())) {
          final m? when m >= 0 => m.round(),
          _ => null,
        };

  /// Its deadline: its own, or the one following its parent's -- none
  /// here when it's measured from its start or another goal's.
  String? get _shownDeadline => switch (_from) {
    _DeadlineFrom.parent =>
      deadlineBefore(widget.parent?.deadline, _offsetMinutes ?? 0) ?? _deadline,
    _DeadlineFrom.date => _deadline,
    _ => null,
  };

  /// How long after what it's measured from it's due: days, if it's
  /// whole days, else minutes; null if what's typed isn't a length.
  Map<String, Object?>? get _afterOffset => deadlineOffset(_after.text);

  /// What its deadline is measured from, as the server takes it, when it's
  /// its start or another goal's; null otherwise.
  Map<String, Object?>? get _deadlineRule => switch (_from) {
    _DeadlineFrom.start => {'after_start': ?_afterOffset},
    _DeadlineFrom.goal => {
      'after_goal': {'id': _afterGoal, ...?_afterOffset},
    },
    _ => null,
  };

  /// What's set, keyed as the server takes it.
  Map<String, Object?> get _fields => {
    'title': _title.text.trim(),
    if (_deadlineRule == null || _ongoing)
      'deadline': _ongoing ? null : _shownDeadline,
    'deadline_offset_minutes': _ongoing ? null : _offsetMinutes,
    'deadline_rule': _ongoing ? null : _deadlineRule,
    'activate_when': _status == 'inactive' && !_ongoing ? _activateWhen : null,
    'ongoing': _ongoing ? true : null,
    'also_serves': _alsoServes.isEmpty ? null : _alsoServes,
    'priority': _priority,
    'background_color': _color,
    'expected_minutes': _expected,
    'required': widget.parent == null ? null : _required,
    'description': _description,
    // A text cleared takes its format with it, on the server.
    'description_format': _description == null
        ? null
        : _descriptionFormat?.wire,
    'definition_of_done': _definitionOfDone,
    'definition_of_done_format': _definitionOfDone == null
        ? null
        : _definitionOfDoneFormat?.wire,
    'attribution_hints': _text(_hints),
  };

  /// The people and circles it's done with and for, keyed as the server
  /// takes them: null for none.
  Map<String, Object?> get _people => {
    'with_ids': _with.isEmpty ? null : namedToJson(_with),
    'for_ids': _for.isEmpty ? null : namedToJson(_for),
  };

  /// A new goal's fields, or what an edit changes.
  Map<String, Object?> get _changes {
    final goal = _goal;
    final fields = _fields;
    if (goal == null) {
      return {
        ...fields,
        ..._people,
        'parent_id': widget.parent?.id,
        'status': _status,
      }..removeWhere((_, v) => v == null);
    }
    bool same(List<Named> a, List<Named> b) =>
        a.length == b.length && a.every(b.contains);
    final before = {
      'title': goal.title,
      'deadline': goal.deadline,
      'deadline_offset_minutes': goal.deadlineOffsetMinutes,
      'deadline_rule': goal.deadlineRule,
      // Activated, what it waited for is cleared anyway.
      'activate_when': _status == 'inactive' ? goal.activateWhen : null,
      'priority': goal.priority,
      'background_color': goal.backgroundColor,
      'expected_minutes': goal.expectedMinutes,
      'required': goal.parentId == null ? null : goal.required,
      'description': goal.description,
      'description_format': goal.description == null
          ? null
          : goal.descriptionFormat?.wire,
      'definition_of_done': goal.definitionOfDone,
      'definition_of_done_format': goal.definitionOfDone == null
          ? null
          : goal.definitionOfDoneFormat?.wire,
      'attribution_hints': goal.attributionHints,
      'ongoing': goal.ongoing ? true : null,
      'also_serves': goal.alsoServes.isEmpty ? null : goal.alsoServes,
    };
    return {
      for (final MapEntry(:key, :value) in fields.entries)
        if (jsonEncode(value) != jsonEncode(before[key])) key: value,
      if (_status != goal.status) 'status': _status,
      if (!same(_with, goal.withWhom)) 'with_ids': _people['with_ids'],
      if (!same(_for, goal.forWhom)) 'for_ids': _people['for_ids'],
    };
  }

  /// Picks who it's done with and for, as an event's are picked.
  Future<void> _pickPeople() async {
    final picked = await showWhoWhereSheet(
      context,
      Facts.named(with_: _with, for_: _for),
      withCaption: 'Who you’ll do it with',
      forCaption: 'Who it’s for, who won’t be part of doing it',
    );
    if (picked == null || !mounted) return;
    setState(() {
      _with = picked.facts.withWhom;
      _for = picked.facts.forWhom;
    });
  }

  String? get _problem {
    if (_title.text.trim().isEmpty) return 'Give it a title.';
    if (_ongoing && (_status == 'done' || _status == 'missed')) {
      return 'An ongoing goal is never $_status: retire it as obsolete.';
    }
    if (_ongoing) return _planProblem;
    if (_follows && _offsetMinutes == null) {
      return "Say how long before its parent's it's due.";
    }
    if (_deadlineRule != null && _afterOffset == null) {
      return "Say how long after it it's due.";
    }
    if (_from == _DeadlineFrom.goal && _afterGoal == null) {
      return 'Pick the goal its deadline comes after.';
    }
    return _planProblem;
  }

  /// What the rules say of the change, as it'd be made.
  String? get _planProblem {
    final goal = _goal;
    final tree = GoalTree(widget.goals);
    if (goal != null && _status == 'done' && goal.status != 'done') {
      final needed = requiredOpen(tree, goal);
      if (needed.isNotEmpty) {
        return 'It needs '
            '${needed.map((g) => '“${goalTitle(g)}”').join(', ')} done first '
            '(or marked missed or obsolete).';
      }
    }
    final changes = goal == null
        ? [
            GoalCreate(Goal.fromJson({'id': '\u0000new', ..._changes})),
          ]
        : [
            GoalBatch([
              // A deadline after a parent's is asked about on saving
              // ([settleDeadline]): judged here as if the parent followed.
              if (_changes['deadline'] case final String deadline
                  when _status == 'active' || _status == 'inactive')
                ...extendingParents(tree, goal, deadline, now: widget.now()),
              ...editing(
                tree,
                goal,
                {..._changes}..remove('status'),
                status: _status,
              ),
            ]),
          ];
    final problems = planned(widget.goals, changes, now: widget.now());
    return problems.isEmpty ? null : problems.join(' ');
  }

  Future<void> _pickDate() async {
    final now = widget.now();
    final picked = await pickDeadline(
      context,
      deadline: _deadline,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 20),
    );
    if (picked == null || !mounted) return;
    setState(() => _deadline = picked);
  }

  Future<void> _pickTime() async {
    final at = deadlineEnd(_deadline);
    if (at == null) return;
    final day = deadlineHasTime(_deadline)
        ? at
        : at.subtract(const Duration(days: 1));
    final picked = await showTimeOfDayPicker(
      context,
      initialTime: deadlineHasTime(_deadline)
          ? TimeOfDay.fromDateTime(at)
          : const TimeOfDay(hour: 17, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(
      () => _deadline = deadlineOf(
        DateTime(day.year, day.month, day.day, picked.hour, picked.minute),
        time: true,
      ),
    );
  }

  /// Edits [text], written in [format], in [showTextEditor], setting it
  /// (null for nothing) and its format with [set] once it's saved.
  Future<void> _editText(
    String title,
    String? text,
    TextFormat? format,
    void Function(String? text, TextFormat format) set,
  ) async {
    final edited = await showTextEditor(
      context,
      title: title,
      text: text,
      format: format,
    );
    if (edited == null || !mounted) return;
    setState(
      () => set(edited.text.isEmpty ? null : edited.text, edited.format),
    );
  }

  /// Picks the goal its deadline comes after: any other goal but one
  /// whose deadline comes, through others, after its own.
  Future<void> _pickAfterGoal() async {
    final tree = GoalTree(widget.goals);
    final self = _goal?.id;
    bool afterSelf(Goal g) {
      final seen = <String>{};
      for (Goal? at = g; at != null;) {
        if (at.id == self) return true;
        if (!seen.add(at.id)) return false;
        at = switch (at.deadlineRule) {
          {'after_goal': {'id': final String id}} => tree[id],
          _ when at.followsParent => tree[at.parentId],
          _ => null,
        };
      }
      return false;
    }

    final pickable = [
      for (final g in byPriority(widget.goals, tree))
        if (g.open && !afterSelf(g)) g,
    ];
    final picked = await pickNode(
      context,
      title: 'Due after',
      nodes: [
        for (final g in pickable)
          PickerNode(
            id: g.id,
            label: goalTitle(g),
            parentId: pickable.any((p) => p.id == g.parentId)
                ? g.parentId
                : null,
            path: [...tree.pathOf(g.id), goalTitle(g)].join(' › '),
            group: pickable.any((c) => c.parentId == g.id),
          ),
      ],
      value: _afterGoal,
      groupsPickable: true,
      marker: (_) => const GoalIcon(size: 18),
      searchHint: 'Search goals',
    );
    if (picked?.id case final id? when mounted) {
      setState(() => _afterGoal = id);
    }
  }

  /// Waits [GoalEditorPage.chordWindow] for a second key after [letter],
  /// saying what it can be ([said]).
  void _arm(String letter, String said) {
    _disarm();
    _chord = letter;
    _chordSaid = said;
    HotkeyScope.maybeOf(context)
        ?.say(said, forAbout: GoalEditorPage.chordWindow);
    _chordTimer = Timer(GoalEditorPage.chordWindow, () {
      _chord = _chordSaid = null;
    });
  }

  /// Stops waiting for a second key.
  void _disarm() {
    _chordTimer?.cancel();
    _chordTimer = null;
    if (_chordSaid case final said?) {
      HotkeyScope.maybeOf(context)?.unsay(said);
    }
    _chord = _chordSaid = null;
  }

  /// Whether the key pressed comes second, after [letter]; it's waited
  /// for no longer, either way.
  bool _secondAfter(String letter) {
    final second = _chord == letter;
    _disarm();
    return second;
  }

  void _say(String message) => HotkeyScope.maybeOf(context)?.say(message);

  /// Highlights [section], scrolled into view: whether it's shown.
  bool _goTo(_Section section) {
    final node = _sections[section]!;
    final context = node.context;
    if (context == null || !context.mounted) return false;
    node.requestFocus();
    context.findRenderObject()?.showOnScreen(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
    );
    return true;
  }

  /// J ([later]) or K: highlights the next section shown, or the one
  /// before -- from the one with focus, or else the first, or the last.
  void _step({required bool later}) {
    final shown = _shownSections;
    if (shown.isEmpty) return;
    final focus = FocusManager.instance.primaryFocus;
    final at = shown.indexWhere((s) {
      final node = _sections[s]!;
      return node == focus || (focus?.ancestors.contains(node) ?? false);
    });
    _goTo(
      at < 0
          ? (later ? shown.first : shown.last)
          : shown[(at + (later ? 1 : -1)).clamp(0, shown.length - 1)],
    );
  }

  /// Home or Shift+J, End or Shift+K ([last]): highlights the first
  /// section shown, or the last.
  void _toEnd({required bool last}) {
    final shown = _shownSections;
    if (shown.isEmpty) return;
    _goTo(last ? shown.last : shown.first);
  }

  /// The sections shown, top to bottom.
  List<_Section> get _shownSections => [
    for (final MapEntry(:key, :value) in _sections.entries)
      if (value.context?.mounted ?? false) key,
  ];

  /// Puts the cursor in [section]'s text field: what's in it selected,
  /// with [selected], or else where it was.
  void _focusText(_Section section, {required bool selected}) {
    final field = _textIn(_sections[section]!);
    if (field == null) return;
    if (selected) return focusField(field);
    field.requestFocus();
    field.context?.findRenderObject()?.showOnScreen(
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
    );
  }

  /// D, D: its date picked -- while it's a date, not measured from
  /// something else.
  void _deadlineDate() {
    if (_from != _DeadlineFrom.date) {
      return _say(
        'Its deadline is measured from something else: pick A date for one',
      );
    }
    unawaited(_pickDate());
  }

  /// S, S: a day it starts from, picked as "From a day…" does.
  void _startsFromDay() {
    final context = _startsDay.context;
    if (context == null || !context.mounted) return;
    _startsDay.requestFocus();
    Actions.maybeInvoke(context, const ActivateIntent());
  }

  void _editDescription() => _editText(
    'Description',
    _description,
    _descriptionFormat,
    (text, format) {
      _description = text;
      _descriptionFormat = format;
    },
  );

  void _editDone() => _editText(
    'Definition of done',
    _definitionOfDone,
    _definitionOfDoneFormat,
    (text, format) {
      _definitionOfDone = text;
      _definitionOfDoneFormat = format;
    },
  );

  List<HotkeyBinding> get _hotkeys => [
    HotkeyBinding(const HotkeyTrigger.key(LogicalKeyboardKey.keyJ), () {
      _disarm();
      _step(later: true);
    }),
    HotkeyBinding(const HotkeyTrigger.key(LogicalKeyboardKey.keyK), () {
      _disarm();
      _step(later: false);
    }),
    // The first section, or the last.
    for (final (trigger, last) in const [
      (HotkeyTrigger.key(LogicalKeyboardKey.home), false),
      (HotkeyTrigger.shift(LogicalKeyboardKey.keyJ), false),
      (HotkeyTrigger.key(LogicalKeyboardKey.end), true),
      (HotkeyTrigger.shift(LogicalKeyboardKey.keyK), true),
    ])
      HotkeyBinding(trigger, () {
        _disarm();
        _toEnd(last: last);
      }),
    HotkeyBinding(const HotkeyTrigger.key(LogicalKeyboardKey.keyD), () {
      if (_secondAfter('d')) return _deadlineDate();
      if (_goTo(_Section.deadline)) {
        _arm(
          'd',
          'D again: its date · E: its description · O: its definition of '
              'done',
        );
      }
    }),
    HotkeyBinding(const HotkeyTrigger.key(LogicalKeyboardKey.keyE), () {
      if (_secondAfter('d')) return _editDescription();
      _focusText(_Section.expected, selected: true);
    }),
    HotkeyBinding(const HotkeyTrigger.key(LogicalKeyboardKey.keyO), () {
      if (_secondAfter('d')) _editDone();
    }, when: () => _chord == 'd'),
    HotkeyBinding(const HotkeyTrigger.key(LogicalKeyboardKey.keyS), () {
      if (_secondAfter('s')) return _startsFromDay();
      if (_goTo(_Section.starts)) {
        _arm('s', 'S again: a day it starts from');
      } else {
        _say("Starts shows while it's inactive");
      }
    }),
    HotkeyBinding(const HotkeyTrigger.key(LogicalKeyboardKey.keyP), () {
      _disarm();
      _goTo(_Section.priority);
    }),
    HotkeyBinding(const HotkeyTrigger.key(LogicalKeyboardKey.keyW), () {
      _disarm();
      unawaited(_pickPeople());
    }),
    HotkeyBinding(const HotkeyTrigger.key(LogicalKeyboardKey.keyH), () {
      _disarm();
      _focusText(_Section.hints, selected: false);
    }),
  ];

  /// [child], the [section] of the page: highlighted while J, K or its
  /// letter has gone to it, [hint] on it while Ctrl is held, and Enter
  /// going into it -- [onEnter], or else its first field.
  Widget _section(
    _Section section, {
    Hotkey? hint,
    VoidCallback? onEnter,
    required Widget child,
  }) => _SectionBox(
    node: _sections[section]!,
    hint: hint,
    onEnter: onEnter,
    child: child,
  );

  @override
  Widget build(BuildContext context) => HotkeyBindings(
    bindings: _hotkeys,
    child: Builder(builder: _page),
  );

  Widget _page(BuildContext context) {
    final theme = Theme.of(context);
    final goal = _goal;
    final parent = widget.parent;
    final tree = GoalTree(widget.goals);
    final problem = _problem;
    final now = widget.now();
    final deadline = _shownDeadline;
    final people = goalPeopleLabel(
      _with,
      _for,
      goalPeopleNames(PlanMemoryScope.of(context)),
    );
    final title = goal == null
        ? (parent == null ? 'New goal' : 'New sub-goal')
        : 'Edit goal';
    return EditPage(
      title: title,
      heading: GoalBarTitle(
        title: title,
        path: parent == null
            ? const []
            : [...tree.pathOf(parent.id), goalTitle(parent)],
      ),
      problem: problem,
      changed: () => _changes.isNotEmpty,
      onSave: () => Navigator.of(context).pop(_changes),
      // In the order the goal's page has them, under the same labels.
      children: [
        _section(
          _Section.title,
          child: TextField(
            controller: _title,
            autofocus: goal == null,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Title',
              hintText: _ongoing
                  ? 'A why that never ends'
                  : 'An outcome you can mark done',
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        if (_canBeOngoing || _ongoing)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Ongoing'),
            subtitle: const Text(
              'A why that never ends: no deadline, never done or missed',
            ),
            value: _ongoing,
            onChanged: (value) => setState(() {
              _ongoing = value;
              if (value && (_status == 'done' || _status == 'missed')) {
                _status = 'active';
              }
            }),
          ),
        const SizedBox(height: 8),
        _section(
          _Section.status,
          child: GoalField(
            label: 'Status',
            child: goal == null
                ? SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'active', label: Text('Active')),
                      ButtonSegment(value: 'inactive', label: Text('Inactive')),
                    ],
                    selected: {_status},
                    onSelectionChanged: (picked) =>
                        setState(() => _status = picked.single),
                  )
                : DropdownButtonFormField<String>(
                    initialValue: _status,
                    items: [
                      for (final MapEntry(:key, :value) in goalStatuses.entries)
                        if (!_ongoing ||
                            key == _status ||
                            (key != 'done' && key != 'missed'))
                          DropdownMenuItem(value: key, child: Text(value)),
                    ],
                    onChanged: (picked) {
                      if (picked != null) setState(() => _status = picked);
                    },
                  ),
          ),
        ),
        if (!_ongoing)
          _section(
            _Section.deadline,
            hint: Hotkey.goalDeadline,
            child: GoalField(
              label: 'Deadline',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final from in _DeadlineFrom.values)
                        if (from != _DeadlineFrom.parent || parent != null)
                          ChoiceChip(
                            label: Text(from.label),
                            selected: _from == from,
                            onSelected: (_) => setState(() {
                              // Untied, it keeps the deadline it had.
                              if (from == _DeadlineFrom.date) {
                                _deadline = _shownDeadline ?? _deadline;
                              }
                              _from = from;
                            }),
                          ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_follows && parent != null)
                    Text(
                      parent.deadline == null
                          ? '“${goalTitle(parent)}” has no deadline yet'
                          : '${deadlineLabel(context, deadline)} · '
                                '${followsLabel(goalTitle(parent), _offsetMinutes ?? 0)}',
                    ),
                  if (_from == _DeadlineFrom.goal)
                    OutlinedButton.icon(
                      icon: const GoalIcon(size: 18),
                      label: Text(switch (tree[_afterGoal]) {
                        final g? => 'After “${goalTitle(g)}” is due',
                        null => 'Pick the goal',
                      }),
                      onPressed: _pickAfterGoal,
                    ),
                  if (_from == _DeadlineFrom.start ||
                      _from == _DeadlineFrom.goal) ...[
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final (label, minutes) in const [
                          ('Same day', 0),
                          ('1 day after', Duration.minutesPerDay),
                          ('1 week after', 7 * Duration.minutesPerDay),
                        ])
                          ChoiceChip(
                            label: Text(label),
                            selected: _after.text.trim() == '$minutes',
                            onSelected: (_) => setState(() {
                              _after.text = '$minutes';
                              _afterPicks++;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DurationField(
                      // Shown anew when a chip sets it.
                      key: ValueKey(('after', _afterPicks)),
                      controller: _after,
                      label: _from == _DeadlineFrom.start
                          ? 'How long after it starts'
                          : "How long after that goal's",
                      units: DurationUnits.weeksDays,
                      onChanged: () => setState(() {}),
                    ),
                  ],
                  if (_follows) ...[
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final (label, minutes) in const [
                          ("Same as parent's", 0),
                          ('1 day before', Duration.minutesPerDay),
                          ('1 week before', 7 * Duration.minutesPerDay),
                        ])
                          ChoiceChip(
                            label: Text(label),
                            selected: _offsetMinutes == minutes,
                            onSelected: (_) => setState(() {
                              _offset.text = '$minutes';
                              _offsetPicks++;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    DurationField(
                      // Shown anew when a chip sets it.
                      key: ValueKey(_offsetPicks),
                      controller: _offset,
                      label: "How long before its parent's",
                      units: DurationUnits.weeksDays,
                      onChanged: () => setState(() {}),
                    ),
                  ] else if (_from == _DeadlineFrom.date) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          icon: const Icon(Icons.event),
                          label: Text(
                            _deadline == null
                                ? 'Pick a date'
                                : deadlineLabel(context, _deadline),
                          ),
                          onPressed: _pickDate,
                        ),
                        if (_deadline != null)
                          TextButton.icon(
                            icon: const Icon(Icons.schedule),
                            label: Text(
                              deadlineHasTime(_deadline)
                                  ? 'Change time'
                                  : 'Add a time',
                            ),
                            onPressed: _pickTime,
                          ),
                        if (deadlineHasTime(_deadline))
                          TextButton(
                            onPressed: () => setState(
                              () => _deadline = _deadline!.split('T').first,
                            ),
                            child: const Text('End of day'),
                          ),
                        if (_deadline != null && _status != 'active')
                          IconButton(
                            tooltip: 'No deadline',
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() => _deadline = null),
                          ),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        ActionChip(
                          label: const Text('End of today'),
                          onPressed: () =>
                              setState(() => _deadline = endOfToday(now)),
                        ),
                        ActionChip(
                          label: const Text('End of this week'),
                          onPressed: () =>
                              setState(() => _deadline = endOfWeek(now)),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (_status == 'inactive' && !_ongoing)
          _section(
            _Section.starts,
            hint: Hotkey.goalStarts,
            child: GoalField(
              label: 'Starts',
              child: GoalStartsEditor(
                value: _activateWhen,
                goals: widget.goals,
                goalId: goal?.id,
                parentId: parent?.id,
                now: widget.now,
                dayFocus: _startsDay,
                onChanged: (value) => setState(() => _activateWhen = value),
              ),
            ),
          ),
        _section(
          _Section.priority,
          hint: Hotkey.goalPriority,
          child: GoalField(
            label: 'Priority',
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                ChoiceChip(
                  showCheckmark: false,
                  label: Text(
                    parent == null
                        ? 'None (P$defaultGoalPriority)'
                        : 'Inherit (P${tree.priorityOf(parent.id)})',
                  ),
                  tooltip: inheritedPriorityLabel(tree, parent?.id),
                  selected: _priority == null,
                  onSelected: (_) => setState(() => _priority = null),
                ),
                for (final p in const [0, 1, 2, 3])
                  ChoiceChip(
                    showCheckmark: false,
                    avatar: CircleAvatar(backgroundColor: priorityColor(p)),
                    label: Text('P$p'),
                    selected: _priority == p,
                    onSelected: (_) => setState(() => _priority = p),
                  ),
              ],
            ),
          ),
        ),
        _section(
          _Section.color,
          child: GoalField(
            label: 'Color',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_color == null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      inheritedColorLabel(
                        tree,
                        parent?.id,
                        _priority ??
                            (parent == null
                                ? defaultGoalPriority
                                : tree.priorityOf(parent.id)),
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ColorPicker(
                  color: parseColor(_color),
                  onChanged: (color) => setState(
                    () => _color = color == null ? null : colorToHex(color),
                  ),
                ),
              ],
            ),
          ),
        ),
        _section(
          _Section.expected,
          hint: Hotkey.goalExpected,
          child: GoalField(
            label: 'Expected time',
            child: DurationField(
              controller: _minutes,
              label: 'How long it should take (optional)',
              onChanged: () => setState(() {}),
            ),
          ),
        ),
        if (parent != null)
          _section(
            _Section.required,
            child: GoalField(
              label: 'Required',
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(requiredLabel(goalTitle(parent), _required)),
                value: _required,
                onChanged: (value) => setState(() => _required = value),
              ),
            ),
          ),
        GoalField(
          label: 'Also serves',
          child: ServesField(
            goals: widget.goals,
            serves: parent?.id,
            alsoServes: _alsoServes,
            canPickMain: false,
            except: goal?.id,
            onChanged: (_, also) => setState(() => _alsoServes = also),
          ),
        ),
        _section(
          _Section.people,
          hint: Hotkey.goalPeople,
          onEnter: _pickPeople,
          child: GoalField(
            label: 'People',
            onTap: _pickPeople,
            child: people == null
                ? const GoalFieldEmpty('Add who it’s with or for')
                : Text(people),
          ),
        ),
        _section(
          _Section.description,
          hint: Hotkey.goalDescription,
          onEnter: _editDescription,
          child: GoalField(
            label: 'Description',
            onTap: _editDescription,
            child: _formatted(
              _description,
              _descriptionFormat,
              'Add description',
            ),
          ),
        ),
        _section(
          _Section.done,
          hint: Hotkey.goalDone,
          onEnter: _editDone,
          child: GoalField(
            label: 'Definition of done',
            onTap: _editDone,
            child: _formatted(
              _definitionOfDone,
              _definitionOfDoneFormat,
              'Add definition of done',
            ),
          ),
        ),
        _section(
          _Section.hints,
          hint: Hotkey.goalHints,
          child: GoalField(
            label: 'Attribution hints',
            child: TextField(
              controller: _hints,
              minLines: 2,
              maxLines: 6,
              decoration: InputDecoration(
                hintText: 'How Claude can tell which events are for it',
                hintStyle: TextStyle(color: theme.hintColor),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
        ),
      ],
    );
  }

  /// A field's [text], written in [format], as it reads, or [empty]
  /// while there's none.
  static Widget _formatted(String? text, TextFormat? format, String empty) =>
      text == null
      ? GoalFieldEmpty(empty)
      : EventDescription(text, format: format, maxLines: 4, expandable: false);
}

/// Names people and circles by id from [memory]: an id it doesn't know,
/// as itself.
String Function(String id) goalPeopleNames(PlanMemory? memory) {
  final byId = memory?.people?.names ?? const <String, String>{};
  return (id) => byId[id] ?? id;
}

/// Who a goal is done with and for, named by [names]: "With Ana, Family
/// (except Sam) · For Sam"; null if no one.
String? goalPeopleLabel(
  List<Named> withWhom,
  List<Named> forWhom,
  String Function(String id) names,
) {
  final parts = [
    if (withWhom.isNotEmpty) 'With ${namedList(withWhom, names)}',
    if (forWhom.isNotEmpty) 'For ${namedList(forWhom, names)}',
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// A field of free text, written in [format], as it reads, tapped to
/// edit: "Add [label]" while there's nothing in it.
class FormattedField extends StatelessWidget {
  const FormattedField({
    super.key,
    required this.label,
    required this.text,
    this.format,
    required this.onTap,
  });

  final String label;
  final String? text;
  final TextFormat? format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelLarge),
                  const SizedBox(height: 4),
                  if (text case final text?)
                    EventDescription(
                      text,
                      format: format,
                      maxLines: 4,
                      expandable: false,
                    )
                  else
                    Text(
                      'Add ${label.toLowerCase()}',
                      style: TextStyle(color: theme.hintColor),
                    ),
                ],
              ),
            ),
            const Icon(Icons.edit_outlined, size: 18),
          ],
        ),
      ),
    );
  }
}

/// [deadline] as the app shows it: "Sat, Nov 1", or "Sat, Nov 1, 5:00 PM".
String deadlineLabel(BuildContext context, String? deadline) {
  final at = deadlineEnd(deadline);
  if (at == null) return deadline ?? '';
  final strings = MaterialLocalizations.of(context);
  if (!deadlineHasTime(deadline)) {
    return strings.formatMediumDate(at.subtract(const Duration(days: 1)));
  }
  return '${strings.formatMediumDate(at)}, '
      '${strings.formatTimeOfDay(TimeOfDay.fromDateTime(at))}';
}

/// The goal editor's sections, top to bottom: for J and K to go between.
enum _Section {
  title,
  status,
  deadline,
  starts,
  priority,
  color,
  expected,
  required,
  people,
  description,
  done,
  hints,
}

/// The first text field in [section], if there's one.
FocusNode? _textIn(FocusNode section) {
  for (final node in section.traversalDescendants) {
    final context = node.context;
    if (context == null || !node.canRequestFocus || node.skipTraversal) {
      continue;
    }
    if (context.widget is EditableText ||
        context.findAncestorWidgetOfExactType<EditableText>() != null) {
      return node;
    }
  }
  return null;
}

/// A section of the goal editor, [child]: [node] highlights it, outlined,
/// for Enter to go into -- [onEnter], or else its first field: a text
/// field, what's in it selected, or what's first to tap, for Tab to go
/// on from. [hint] shows on it while Ctrl is held.
class _SectionBox extends StatelessWidget {
  const _SectionBox({
    required this.node,
    this.hint,
    this.onEnter,
    required this.child,
  });

  final FocusNode node;
  final Hotkey? hint;
  final VoidCallback? onEnter;
  final Widget child;

  void _enter() {
    if (onEnter case final onEnter?) return onEnter();
    if (_textIn(node) case final field?) return focusField(field);
    node.traversalDescendants
        .where((n) => n.canRequestFocus && !n.skipTraversal)
        .firstOrNull
        ?.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final box = Focus(
      focusNode: node,
      onKeyEvent: (node, event) {
        final key = event.logicalKey;
        if (event is! KeyDownEvent ||
            !node.hasPrimaryFocus ||
            (key != LogicalKeyboardKey.enter &&
                key != LogicalKeyboardKey.numpadEnter)) {
          return KeyEventResult.ignored;
        }
        _enter();
        return KeyEventResult.handled;
      },
      child: Builder(
        builder: (context) {
          final highlighted = Focus.of(context).hasPrimaryFocus;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              child,
              if (highlighted)
                Positioned.fill(
                  left: -6,
                  right: -6,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
    return hint == null ? box : HotkeyHint(hint!, child: box);
  }
}

/// What a goal's deadline in the editor is measured from: a date given,
/// its parent's (before it), its start, or another goal's (after them).
enum _DeadlineFrom {
  date('A date'),
  parent("Before its parent's"),
  start('After it starts'),
  goal("After another goal's");

  const _DeadlineFrom(this.label);

  final String label;
}
