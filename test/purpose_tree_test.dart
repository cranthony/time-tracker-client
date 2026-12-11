import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker_client/models/goal.dart';
import 'package:time_tracker_client/models/habit.dart';
import 'package:time_tracker_client/models/purposes.dart';
import 'package:time_tracker_client/models/trait.dart';
import 'package:time_tracker_client/widgets/purpose_tree.dart';

void main() {
  final since = DateTime(2026, 9, 1);

  Goal goal(
    String id, {
    String? parentId,
    bool ongoing = false,
    String status = 'active',
    List<StatusChange>? history,
  }) => Goal(
    id: id,
    title: id,
    parentId: parentId,
    ongoing: ongoing,
    status: status,
    deadline: ongoing ? null : '2026-12-31',
    history: history ?? [StatusChange(status, DateTime(2026, 10, 1))],
  );

  final goals = [
    goal('Fount of life', ongoing: true),
    goal('Serve others', parentId: 'Fount of life', ongoing: true),
    goal('Be a light', parentId: 'Fount of life', ongoing: true),
    goal('Help a friend move', parentId: 'Serve others'),
    goal(
      'Old favor',
      parentId: 'Serve others',
      status: 'done',
      history: [
        StatusChange('active', DateTime(2026, 9, 2)),
        StatusChange('missed', DateTime(2026, 9, 9)),
        StatusChange('active', DateTime(2026, 9, 9)),
        StatusChange('done', DateTime(2026, 9, 12)),
      ],
    ),
    goal('Return a jacket'),
  ];
  const teach = Habit(
    id: 'teach',
    name: 'Teach weekly',
    actionId: 'a',
    serves: 'Serve others',
  );
  const sing = Habit(id: 'sing', name: 'Sing daily', actionId: 'b');
  const brave = Trait(id: 'brave', name: 'Brave', serves: 'Be a light');
  const calm = Trait(id: 'calm', name: 'Calm');

  test('the purposes are the ongoing goals, as a tree, each with its hows', () {
    final tree = purposeTree(
      goals,
      habits: [teach, sing],
      traits: [brave, calm],
      spent: {'Serve others': const Duration(hours: 3)},
      since: since,
    );
    expect(
      [for (final p in tree) (p.goal.id, p.depth)],
      [('Fount of life', 0), ('Be a light', 1), ('Serve others', 1)],
    );
    final serve = tree.last;
    expect([for (final g in serve.openGoals) g.id], ['Help a friend move']);
    expect(serve.habits, [teach]);
    expect((serve.done, serve.missed), (1, 1));
    expect(serve.spent, const Duration(hours: 3));
    expect(tree[1].traits, [brave]);
    // Everything under it counts toward the top.
    expect((tree.first.done, tree.first.missed), (1, 1));
    expect(tree.first.empty, isTrue);
  });

  test('what serves no purpose is unfiled', () {
    final left = unfiled(goals, habits: [teach, sing], traits: [brave, calm]);
    expect([for (final g in left.goals) g.id], ['Return a jacket']);
    expect(left.habits, [sing]);
    expect(left.traits, [calm]);
  });

  testWidgets('the tree shows each purpose and opens its hows', (tester) async {
    Goal? opened;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PurposeTree(
            purposes: purposeTree(goals, habits: [teach], since: since),
            unfiled: unfiled(goals, habits: [teach, sing]),
            onGoal: (g) => opened = g,
          ),
        ),
      ),
    );
    expect(find.text('Fount of life'), findsOneWidget);
    expect(
      find.text('1 goal, 1 habit\n1 done, 1 missed, last 90 days'),
      findsOneWidget,
    );
    expect(find.textContaining('Nothing serves it yet'), findsNWidgets(2));
    await tester.tap(find.text('Serve others'));
    await tester.pumpAndSettle();
    expect(find.text('Teach weekly'), findsOneWidget);
    await tester.tap(find.text('Help a friend move'));
    expect(opened?.id, 'Help a friend move');
    expect(find.text('Unfiled'), findsOneWidget);
  });
}
