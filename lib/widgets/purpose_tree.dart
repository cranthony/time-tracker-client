import 'package:flutter/material.dart';

import '../models/goal.dart';
import '../models/habit.dart';
import '../models/purposes.dart';
import '../models/trait.dart';
import 'durations.dart';
import 'goal_icon.dart';
import 'goal_tile.dart' show goalColor;

/// The user's purposes, as a tree: each ongoing goal ([purposes]),
/// indented under the one it serves, with how it's going -- the time
/// spent toward it, its goals done and missed lately ([windowLabel]),
/// and how many goals, habits and traits serve it -- and, opened, those
/// hows: the open dated goals directly under it, then its habits and
/// traits. A purpose nothing serves yet says so. Then what's [unfiled]:
/// what serves no purpose yet. Tapping a goal calls [onGoal]; a habit,
/// [onHabit].
class PurposeTree extends StatelessWidget {
  const PurposeTree({
    super.key,
    required this.purposes,
    required this.unfiled,
    required this.onGoal,
    this.onHabit,
    this.windowLabel = 'last 90 days',
    this.padding,
  });

  final List<Purpose> purposes;
  final Unfiled unfiled;
  final ValueChanged<Goal> onGoal;
  final ValueChanged<Habit>? onHabit;
  final String windowLabel;
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (purposes.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: const [
          Text(
            'No purposes yet. Make a goal ongoing -- a why that never '
            'ends, like "Serve others" -- and put goals under it, or have '
            'habits and traits serve it.',
          ),
        ],
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: padding,
      children: [
        for (final p in purposes) _purpose(context, p),
        if (!unfiled.isEmpty) ...[
          const Divider(height: 24),
          ExpansionTile(
            key: const PageStorageKey('purposes unfiled'),
            leading: Icon(Icons.inbox_outlined, color: theme.hintColor),
            title: const Text('Unfiled'),
            subtitle: Text(
              '${_counts(unfiled.goals.length, unfiled.habits.length, unfiled.traits.length)}'
              ' serving no purpose yet',
            ),
            children: _hows(
              context,
              unfiled.goals,
              unfiled.habits,
              unfiled.traits,
            ),
          ),
        ],
      ],
    );
  }

  Widget _purpose(BuildContext context, Purpose p) {
    final theme = Theme.of(context);
    final minutes = p.spent.inMinutes;
    final lines = [
      if (p.empty)
        'Nothing serves it yet'
      else
        _counts(p.openGoals.length, p.habits.length, p.traits.length),
      [
        if (minutes > 0) '${formatMinutes(minutes)} spent',
        if (p.done > 0 || p.missed > 0)
          '${p.done} done, ${p.missed} missed, $windowLabel',
      ].join(' · '),
    ].where((l) => l.isNotEmpty);
    return Padding(
      padding: EdgeInsetsDirectional.only(start: 16.0 * p.depth),
      child: ExpansionTile(
        key: PageStorageKey('purpose ${p.goal.id}'),
        leading: GoalIcon(color: goalColor(context, p.goal)),
        title: Text(
          goalTitle(p.goal),
          style: p.depth == 0
              ? theme.textTheme.titleMedium
              : theme.textTheme.bodyLarge,
        ),
        subtitle: Text(lines.join('\n')),
        trailing: IconButton(
          tooltip: 'Open',
          icon: const Icon(Icons.chevron_right),
          onPressed: () => onGoal(p.goal),
        ),
        childrenPadding: const EdgeInsetsDirectional.only(start: 16),
        children: p.empty
            ? [
                ListTile(
                  dense: true,
                  title: Text(
                    'Put a goal under it, or have a habit or trait serve it.',
                    style: TextStyle(color: theme.hintColor),
                  ),
                ),
              ]
            : _hows(context, p.openGoals, p.habits, p.traits),
      ),
    );
  }

  List<Widget> _hows(
    BuildContext context,
    List<Goal> goals,
    List<Habit> habits,
    List<Trait> traits,
  ) => [
    for (final g in goals)
      ListTile(
        dense: true,
        leading: GoalIcon(size: 18, color: goalColor(context, g)),
        title: Text(goalTitle(g)),
        subtitle: g.deadline == null
            ? null
            : Text('Due ${g.deadline!.replaceFirst('T', ' ')}'),
        onTap: () => onGoal(g),
      ),
    for (final h in habits)
      ListTile(
        dense: true,
        leading: const Icon(Icons.repeat, size: 18),
        title: Text(habitName(h)),
        subtitle: const Text('Habit'),
        onTap: onHabit == null ? null : () => onHabit!(h),
      ),
    for (final t in traits)
      ListTile(
        dense: true,
        leading: const Icon(Icons.psychology_outlined, size: 18),
        title: Text(t.name),
        subtitle: const Text('Trait'),
      ),
  ];

  static String _counts(int goals, int habits, int traits) => [
    if (goals > 0) '$goals goal${goals == 1 ? '' : 's'}',
    if (habits > 0) '$habits habit${habits == 1 ? '' : 's'}',
    if (traits > 0) '$traits trait${traits == 1 ? '' : 's'}',
  ].join(', ');
}
