import 'goal.dart';
import 'habit.dart';
import 'trait.dart';

/// One ongoing goal -- a why that never ends -- with its hows: the dated
/// goals under it, the habits and traits that serve it, and how it's been
/// going -- for the purpose tree.
class Purpose {
  const Purpose({
    required this.goal,
    required this.depth,
    required this.openGoals,
    required this.habits,
    required this.traits,
    required this.done,
    required this.missed,
    required this.spent,
  });

  final Goal goal;

  /// How many ongoing goals it's under.
  final int depth;

  /// The open dated goals directly under it (not under one of its ongoing
  /// sub-goals): its hows that end.
  final List<Goal> openGoals;

  /// The habits and traits whose [Habit.serves] or [Trait.serves] it is.
  final List<Habit> habits;
  final List<Trait> traits;

  /// The goals under it, at any depth, done -- or missed, each time -- in
  /// the window, by when.
  final int done;
  final int missed;

  /// The time spent toward it and everything under it, as given.
  final Duration spent;

  /// Whether nothing serves it yet: no goal, habit or trait under it.
  bool get empty => openGoals.isEmpty && habits.isEmpty && traits.isEmpty;
}

/// What serves no ongoing goal: the open dated goals not under one, and
/// the active habits and traits that serve no goal.
class Unfiled {
  const Unfiled({
    this.goals = const [],
    this.habits = const [],
    this.traits = const [],
  });

  final List<Goal> goals;
  final List<Habit> habits;
  final List<Trait> traits;

  bool get isEmpty => goals.isEmpty && habits.isEmpty && traits.isEmpty;
}

/// [goals]' open ongoing goals as a tree, outermost first, each followed
/// by those under it: with what serves each among [habits] and [traits],
/// how many goals under each were done and missed since [since], and the
/// time in [spent] (by goal id, a parent's counting what's under it).
List<Purpose> purposeTree(
  List<Goal> goals, {
  List<Habit> habits = const [],
  List<Trait> traits = const [],
  Map<String, Duration> spent = const {},
  required DateTime since,
}) {
  final tree = GoalTree(goals);
  final out = <Purpose>[];
  void add(Goal goal, int depth) {
    final under = tree.descendantsOf(goal.id);
    var done = 0;
    var missed = 0;
    for (final g in under) {
      for (final c in g.history) {
        if (c.at.isBefore(since)) continue;
        if (c.status == 'done') done++;
        if (c.status == 'missed') missed++;
      }
    }
    out.add(
      Purpose(
        goal: goal,
        depth: depth,
        openGoals: [
          for (final g in byPriority(tree.childrenOf(goal.id), tree))
            if (g.open && !g.ongoing) g,
        ],
        habits: [
          for (final h in habits)
            if (h.active && h.serves == goal.id) h,
        ],
        traits: [
          for (final t in traits)
            if (t.status == 'active' && t.serves == goal.id) t,
        ],
        done: done,
        missed: missed,
        spent: spent[goal.id] ?? Duration.zero,
      ),
    );
    for (final child in byPriority(tree.childrenOf(goal.id), tree)) {
      if (child.ongoing && child.open) add(child, depth + 1);
    }
  }

  for (final top in byPriority(tree.topLevel, tree)) {
    if (top.ongoing && top.open) add(top, 0);
  }
  return out;
}

/// What in [goals], [habits] and [traits] serves no ongoing goal: open
/// dated goals with none above them, and active habits and traits that
/// serve no goal there is.
Unfiled unfiled(
  List<Goal> goals, {
  List<Habit> habits = const [],
  List<Trait> traits = const [],
}) {
  final tree = GoalTree(goals);
  bool known(String? id) => id != null && tree[id] != null;
  return Unfiled(
    goals: [
      for (final g in byPriority(tree.topLevel, tree))
        if (g.open && !g.ongoing) g,
    ],
    habits: [
      for (final h in habits)
        if (h.active && !known(h.serves)) h,
    ],
    traits: [
      for (final t in traits)
        if (t.status == 'active' && !known(t.serves)) t,
    ],
  );
}
