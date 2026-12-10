import 'package:flutter/material.dart';

import '../models/goal.dart';
import 'goal_icon.dart';
import 'picker_sheet.dart';
import 'tree_picker.dart';

/// [goals]' open ones, as a [TreePicker] shows them: each under its
/// parent, if that's listed too, with its path -- ongoing goals, the whys
/// a habit or trait serves, first. Not [except], nor any under it.
List<PickerNode> servedGoalNodes(List<Goal> goals, {String? except}) {
  final tree = GoalTree(goals);
  final listed = [
    for (final g in byPriority(goals, tree))
      if (g.open && (except == null || !tree.isWithin(g.id, except))) g,
  ]..sort((a, b) => (a.ongoing == b.ongoing) ? 0 : (a.ongoing ? -1 : 1));
  final ids = {for (final g in listed) g.id};
  return [
    for (final g in listed)
      PickerNode(
        id: g.id,
        label: goalTitle(g),
        parentId: ids.contains(g.parentId) ? g.parentId : null,
        path: [...tree.pathOf(g.id), goalTitle(g)].join(' › '),
        group: listed.any((c) => c.parentId == g.id),
        detail: g.ongoing ? 'Ongoing' : null,
      ),
  ];
}

/// The goals a habit, trait or goal serves, as the app shows them: with
/// [canPickMain], the one it serves ([serves], picked from [goals], or
/// none), then the others it also serves ([alsoServes]) as chips, each
/// removable, and a button to pick more. Calls [onChanged] with both.
/// A goal's own parent is its main why, so a goal's editor shows only
/// the others ([canPickMain] false), never [except] -- itself.
class ServesField extends StatelessWidget {
  const ServesField({
    super.key,
    required this.goals,
    required this.serves,
    required this.alsoServes,
    required this.onChanged,
    this.canPickMain = true,
    this.except,
  });

  final List<Goal> goals;
  final String? serves;
  final List<String> alsoServes;
  final void Function(String? serves, List<String> alsoServes) onChanged;
  final bool canPickMain;
  final String? except;

  @override
  Widget build(BuildContext context) {
    final tree = GoalTree(goals);
    final nodes = servedGoalNodes(goals, except: except);
    String label(String id) => switch (tree[id]) {
      final g? => goalTitle(g),
      null => '(a goal that’s gone)',
    };
    Future<void> pickMore() async {
      final picked = await pickNodes(
        context,
        title: 'Also serves',
        nodes: [
          for (final n in nodes)
            if (n.id != serves) n,
        ],
        picked: alsoServes,
        groupsPickable: true,
        marker: (_) => const GoalIcon(size: 18),
        searchHint: 'Search goals',
        empty: 'No goals yet.',
      );
      if (picked != null) onChanged(serves, picked);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (canPickMain)
          PickerField(
            label: 'Serves',
            nodes: nodes,
            value: serves,
            none: 'Nothing yet (unfiled)',
            groupsPickable: true,
            marker: (_) => const GoalIcon(size: 18),
            searchHint: 'Search goals',
            onChanged: (id) => onChanged(id, [
              for (final a in alsoServes)
                if (a != id) a,
            ]),
          ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final id in alsoServes)
              InputChip(
                avatar: const GoalIcon(size: 16),
                label: Text(label(id)),
                tooltip: [...tree.pathOf(id), label(id)].join(' › '),
                onDeleted: () => onChanged(serves, [
                  for (final a in alsoServes)
                    if (a != id) a,
                ]),
              ),
            TextButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: Text(alsoServes.isEmpty ? 'Also serves…' : 'More…'),
              onPressed: pickMore,
            ),
          ],
        ),
      ],
    );
  }
}
