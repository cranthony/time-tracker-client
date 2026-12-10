import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker_client/models/goal.dart';
import 'package:time_tracker_client/models/habit.dart';
import 'package:time_tracker_client/models/trait.dart';
import 'package:time_tracker_client/widgets/goal_editor.dart';
import 'package:time_tracker_client/widgets/hotkeys.dart';

void main() {
  final now = DateTime(2026, 12, 10, 12);
  final started = [StatusChange('active', DateTime(2026, 12, 1))];

  Goal why({String id = 'why', String? parentId, String status = 'active'}) =>
      Goal(
        id: id,
        title: id == 'why' ? 'Be a source of life' : 'Serve others',
        parentId: parentId,
        ongoing: true,
        status: status,
        history: [StatusChange(status, DateTime(2026, 12, 1))],
      );

  test('ongoing and also_serves are read, and sent only when set', () {
    final goal = Goal.fromJson({
      'id': 'serve',
      'title': 'Serve others',
      'ongoing': true,
      'also_serves': ['light', ''],
      'status': 'active',
    });
    expect(goal.ongoing, isTrue);
    expect(goal.alsoServes, ['light']);
    expect(goal.toJson()['ongoing'], isTrue);
    expect(goal.toJson()['also_serves'], ['light']);
    final dated = Goal.fromJson({'id': 'x', 'title': 'X', 'deadline': 'a'});
    expect(dated.ongoing, isFalse);
    expect(dated.toJson().containsKey('ongoing'), isFalse);
    expect(dated.toJson().containsKey('also_serves'), isFalse);
  });

  test('habits and traits keep the goals they serve', () {
    final habit = Habit.fromJson({
      'id': 'teach',
      'name': 'Teach weekly',
      'action_id': 'a',
      'serves': 'serve',
      'also_serves': ['light'],
    });
    expect(habit.serves, 'serve');
    expect(habit.alsoServes, ['light']);
    expect(habit.toJson()['serves'], 'serve');
    expect(habit.withCancelledEvents(const []).serves, 'serve');
    final trait = Trait.fromJson({
      'id': 'brave',
      'name': 'Brave',
      'serves': 'light',
    });
    expect(trait.serves, 'light');
    expect(trait.toJson()['serves'], 'light');
    expect(
      Trait.fromJson({'name': 'X'}).toJson().containsKey('serves'),
      isFalse,
    );
  });

  test('an ongoing goal needs no deadline, but is never done, nor under an '
      'end', () {
    final serve = why(id: 'serve', parentId: 'why');
    expect(goalProblems([why(), serve]), isEmpty);
    final favor = Goal(
      id: 'favor',
      title: 'Help a friend move',
      parentId: 'serve',
      deadline: '2026-12-20',
      history: started,
    );
    expect(goalProblems([why(), serve, favor]), isEmpty);
    expect(goalProblems([why(status: 'done')]).single, contains('never done'));
    final under = Goal(
      id: 'forever',
      title: 'Forever',
      parentId: 'favor',
      ongoing: true,
      history: started,
    );
    expect(
      goalProblems([why(), serve, favor, under]),
      contains('“Forever” is ongoing, so its parent must be ongoing too.'),
    );
    expect(
      goalProblems([
        why(),
        Goal(
          id: 'x',
          title: 'X',
          deadline: '2026-12-20',
          alsoServes: const ['gone'],
          history: started,
        ),
      ]),
      contains("A goal “X” also serves isn't a goal."),
    );
  });

  testWidgets('made ongoing in the editor, a goal drops its deadline', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dated = Goal(
      id: 'speak',
      title: 'Speak truth',
      parentId: 'why',
      deadline: '2026-12-20',
      history: started,
    );
    Map<String, Object?>? saved;
    final hotkeys = Hotkeys();
    await tester.pumpWidget(
      MaterialApp(
        navigatorObservers: [hotkeys],
        builder: (context, child) =>
            HotkeyScope(hotkeys: hotkeys, child: child!),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => saved = await showGoalEditor(
              context,
              goal: dated,
              goals: [why(), dated],
              now: () => now,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Deadline'), findsWidgets);

    await tester.tap(find.widgetWithText(SwitchListTile, 'Ongoing'));
    await tester.pumpAndSettle();
    expect(find.text('A why that never ends'), findsOneWidget);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved, {'deadline': null, 'ongoing': true});
  });
}
