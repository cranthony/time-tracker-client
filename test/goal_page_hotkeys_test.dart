import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker_client/models/goal.dart';
import 'package:time_tracker_client/outbox/action_writes.dart';
import 'package:time_tracker_client/screens/goal_screen.dart';
import 'package:time_tracker_client/screens/plan_screen.dart';
import 'package:time_tracker_client/services/actions_repository.dart';
import 'package:time_tracker_client/services/events_repository.dart';
import 'package:time_tracker_client/services/goals_repository.dart';
import 'package:time_tracker_client/services/notes_repository.dart';
import 'package:time_tracker_client/widgets/duration_field.dart';
import 'package:time_tracker_client/widgets/goal_editor.dart';
import 'package:time_tracker_client/widgets/goal_tile.dart';
import 'package:time_tracker_client/widgets/hotkeys.dart';

void main() {
  late Hotkeys hotkeys;

  Widget withHotkeys(Widget home) {
    hotkeys = Hotkeys();
    return MaterialApp(
      navigatorObservers: [hotkeys],
      builder: (context, child) => HotkeyScope(hotkeys: hotkeys, child: child!),
      home: home,
    );
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  Goal goal(String id, String title, {String? parent}) => Goal.fromJson({
    'id': id,
    'title': title,
    'parent_id': parent,
    'status': 'active',
    // Far ahead: deactivating until a time checks it by the real clock.
    'deadline': '2099-12-01',
    'history': [
      {'status': 'active', 'at': '2026-10-01T09:00:00'},
    ],
  });

  /// A goal's page, with two sub-goals.
  Future<void> pumpGoal(WidgetTester tester) async {
    // Tall enough for the page's fields and its sub-goals under them.
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = InMemoryActionsRepository();
    await tester.pumpWidget(
      withHotkeys(
        GoalsScope(
          repository: InMemoryGoalsRepository([
            goal('ship', 'Ship the app'),
            goal('pane', 'Write the pane', parent: 'ship'),
            goal('icon', 'Draw the icon', parent: 'ship'),
          ], () => DateTime(2026, 10, 17, 9)),
          child: PlanScreen(
            repository: repo,
            outbox: ActionWrites.local(repo)..start(),
            serverLabel: 'offline demo',
            eventsRepository: InMemoryEventsRepository(const []),
            notesRepository: InMemoryNotesRepository(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ship the app'));
    await tester.pumpAndSettle();
    expect(find.byType(GoalScreen), findsOneWidget);
  }

  /// The sub-goal highlighted: its row, not a button in it.
  String? highlighted() {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context?.findAncestorWidgetOfExactType<IconButton>() != null) {
      return null;
    }
    return context?.findAncestorWidgetOfExactType<GoalTile>()?.goal.title;
  }

  testWidgets("J and K go from sub-goal to sub-goal on a goal's page, not "
      'to the buttons over them or the history under them', (tester) async {
    await pumpGoal(tester);
    final titles = [
      for (final tile in tester.widgetList<GoalTile>(
        find.descendant(
          of: find.byType(GoalScreen),
          matching: find.byType(GoalTile),
        ),
      ))
        tile.goal.title,
    ];
    expect(titles, hasLength(2));

    await press(tester, LogicalKeyboardKey.keyJ);
    expect(highlighted(), titles[0]);
    await press(tester, LogicalKeyboardKey.keyJ);
    expect(highlighted(), titles[1]);
    await press(tester, LogicalKeyboardKey.keyJ);
    expect(highlighted(), titles[1]);
    await press(tester, LogicalKeyboardKey.keyK);
    expect(highlighted(), titles[0]);
  });

  testWidgets("Home and End go to a goal's first and last sub-goal", (
    tester,
  ) async {
    await pumpGoal(tester);
    final titles = [
      for (final tile in tester.widgetList<GoalTile>(
        find.descendant(
          of: find.byType(GoalScreen),
          matching: find.byType(GoalTile),
        ),
      ))
        tile.goal.title,
    ];
    await press(tester, LogicalKeyboardKey.end);
    expect(highlighted(), titles.last);
    await press(tester, LogicalKeyboardKey.home);
    expect(highlighted(), titles.first);
  });

  /// The status on the goal's page that's on top.
  String status(WidgetTester tester) => tester
      .widget<Text>(
        find.descendant(
          of: find.descendant(
            of: find.byType(GoalScreen).last,
            matching: find.byType(Chip),
          ),
          matching: find.byType(Text),
        ),
      )
      .data!;

  /// The page of a sub-goal of [pumpGoal]'s, with none under it.
  Future<void> pumpSubGoal(WidgetTester tester) async {
    await pumpGoal(tester);
    await tester.tap(find.text('Write the pane'));
    await tester.pumpAndSettle();
    expect(status(tester), 'Active');
  }

  testWidgets("D on a goal's page marks it done, once its note is in", (
    tester,
  ) async {
    await pumpSubGoal(tester);
    await press(tester, LogicalKeyboardKey.keyD);
    expect(find.text('Mark Write the pane done'), findsOneWidget);
    expect(status(tester), 'Active');
    // Typed in the note, D is a letter, not the hotkey.
    await tester.enterText(find.byType(TextField), 'Drafted');
    await press(tester, LogicalKeyboardKey.keyD);
    expect(status(tester), 'Active');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(status(tester), 'Done');
    // Done, it can't be again.
    await press(tester, LogicalKeyboardKey.keyD);
    expect(status(tester), 'Done');
  });

  testWidgets("M on a goal's page marks it missed", (tester) async {
    await pumpSubGoal(tester);
    await press(tester, LogicalKeyboardKey.keyM);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(status(tester), 'Missed');
  });

  testWidgets("T on a goal's page marks it missed to try again, by a day "
      'picked', (tester) async {
    await pumpSubGoal(tester);
    await press(tester, LogicalKeyboardKey.keyT);
    expect(find.text('Try again by'), findsOneWidget);
  });

  testWidgets("Deactivate until on a goal's page deactivates it, waiting "
      'for what is picked', (tester) async {
    await pumpSubGoal(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Deactivate until…'));
    await tester.pumpAndSettle();
    final deactivate = find.widgetWithText(FilledButton, 'Deactivate');
    // Waiting for nothing, it's just deactivated: that's its own button.
    expect(tester.widget<FilledButton>(deactivate).onPressed, isNull);

    await tester.tap(find.text('From a day…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(deactivate).onPressed, isNotNull);
    await tester.tap(deactivate);
    await tester.pumpAndSettle();

    expect(status(tester), 'Inactive');
    expect(find.text('Starts'), findsOneWidget);
    expect(find.textContaining('From '), findsOneWidget);
  });

  testWidgets('From a day can wait for a time on it too, 9 AM to start '
      'with', (tester) async {
    await pumpSubGoal(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Deactivate until…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('From a day…'));
    await tester.pumpAndSettle();
    expect(find.text('Starts from'), findsOneWidget);
    await tester.tap(find.text('Add a time'));
    await tester.pumpAndSettle();
    // The time picker's OK, over the day picker's.
    await tester.tap(find.text('OK').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^From .*, 9:00 AM$')), findsOneWidget);
  });

  testWidgets('Deactivate until for a while waits until that many days '
      'and hours on, at a time', (tester) async {
    await pumpSubGoal(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Deactivate until…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('For a while…'));
    await tester.pumpAndSettle();
    expect(find.text('For how long'), findsOneWidget);

    // A day, to start with.
    expect(find.textContaining('Until '), findsOneWidget);
    final field = find.descendant(
      of: find.byType(DurationField),
      matching: find.byType(TextField),
    );
    // None at all isn't a while.
    await tester.enterText(field, '0');
    await tester.pump();
    final ok = find.widgetWithText(FilledButton, 'OK');
    expect(tester.widget<FilledButton>(ok).onPressed, isNull);

    await tester.enterText(field, '1d 3h');
    await tester.pump();
    expect(find.textContaining('Until '), findsOneWidget);
    await tester.tap(ok);
    await tester.pumpAndSettle();
    // A time, not just a day.
    expect(find.textContaining(RegExp(r'^From .*\d:\d\d')), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Deactivate'));
    await tester.pumpAndSettle();
    expect(status(tester), 'Inactive');
    expect(find.textContaining(RegExp(r'^From .*\d:\d\d')), findsOneWidget);
  });

  testWidgets('Deactivate until, cancelled, leaves the goal active', (
    tester,
  ) async {
    await pumpSubGoal(tester);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Deactivate until…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(status(tester), 'Active');
  });

  Future<void> ctrlEnter(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
  }

  testWidgets("I on a goal's page asks until what to deactivate it, and "
      'Ctrl+Enter deactivates it once something is picked', (tester) async {
    await pumpSubGoal(tester);
    await press(tester, LogicalKeyboardKey.keyI);
    expect(find.text('Deactivate Write the pane until'), findsOneWidget);

    // Nothing picked, its button can't be pressed: nor can Ctrl+Enter.
    await ctrlEnter(tester);
    expect(find.text('Deactivate Write the pane until'), findsOneWidget);

    await tester.tap(find.text('From a day…'));
    await tester.pumpAndSettle();
    await ctrlEnter(tester);
    expect(find.text('Deactivate Write the pane until'), findsOneWidget);
    expect(status(tester), 'Active');

    await ctrlEnter(tester);
    expect(find.text('Deactivate Write the pane until'), findsNothing);
    expect(status(tester), 'Inactive');

    // Inactive, it can't be deactivated again.
    await press(tester, LogicalKeyboardKey.keyI);
    expect(find.text('Deactivate Write the pane until'), findsNothing);
  });

  testWidgets('Ctrl+Enter takes the while typed in For how long', (
    tester,
  ) async {
    await pumpSubGoal(tester);
    await press(tester, LogicalKeyboardKey.keyI);
    await tester.tap(find.text('For a while…'));
    await tester.pumpAndSettle();
    final field = find.descendant(
      of: find.byType(DurationField),
      matching: find.byType(TextField),
    );
    // None at all isn't a while: it stays open.
    await tester.enterText(field, '0');
    await tester.pump();
    await ctrlEnter(tester);
    expect(find.text('For how long'), findsOneWidget);

    await tester.enterText(field, '1d 3h');
    await tester.pump();
    await ctrlEnter(tester);
    expect(find.text('For how long'), findsNothing);
    expect(find.textContaining(RegExp(r'^From .*\d:\d\d')), findsOneWidget);
  });

  testWidgets('Ctrl+Enter marks it done from the note dialog, and only it', (
    tester,
  ) async {
    await pumpSubGoal(tester);
    await press(tester, LogicalKeyboardKey.keyD);
    expect(find.text('Mark Write the pane done'), findsOneWidget);
    await ctrlEnter(tester);
    expect(find.text('Mark Write the pane done'), findsNothing);
    expect(status(tester), 'Done');
    // Still on its page.
    expect(find.text('Write the pane'), findsWidgets);
  });

  testWidgets('Ctrl+Enter marks it done from the dialog for its open '
      'sub-goals', (tester) async {
    await pumpGoal(tester);
    await press(tester, LogicalKeyboardKey.keyD);
    expect(
      find.text("What becomes of what's still open under it?"),
      findsOneWidget,
    );
    await ctrlEnter(tester);
    expect(
      find.text("What becomes of what's still open under it?"),
      findsNothing,
    );
    expect(status(tester), 'Done');
  });

  testWidgets("Ctrl+Enter presses the time picker's OK, then the day "
      "picker's under it", (tester) async {
    await pumpSubGoal(tester);
    await press(tester, LogicalKeyboardKey.keyI);
    await tester.tap(find.text('From a day…'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a time'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);

    await ctrlEnter(tester);
    expect(find.byType(TimePickerDialog), findsNothing);
    expect(find.text('Starts from'), findsOneWidget);

    await ctrlEnter(tester);
    expect(find.text('Starts from'), findsNothing);
    expect(find.textContaining(RegExp(r'^From .*, 9:00 AM$')), findsOneWidget);
  });

  testWidgets("E on a goal's page edits it", (tester) async {
    await pumpGoal(tester);
    await press(tester, LogicalKeyboardKey.keyE);
    final editor = tester.widget<GoalEditorPage>(find.byType(GoalEditorPage));
    expect(editor.goal?.id, 'ship');
  });

  testWidgets("U goes up a level: from a goal's editor to its page, and "
      'from there to the Plan page', (tester) async {
    await pumpGoal(tester);
    await press(tester, LogicalKeyboardKey.keyE);
    expect(find.byType(GoalEditorPage), findsOneWidget);

    await press(tester, LogicalKeyboardKey.keyU);
    expect(find.byType(GoalEditorPage), findsNothing);
    expect(find.byType(GoalScreen), findsOneWidget);

    await press(tester, LogicalKeyboardKey.keyU);
    expect(find.byType(GoalScreen), findsNothing);
    expect(find.byType(PlanScreen), findsOneWidget);

    // Nothing over the first page: nothing to go up from.
    await press(tester, LogicalKeyboardKey.keyU);
    expect(find.byType(PlanScreen), findsOneWidget);
  });

  testWidgets('Esc goes up a level as U does', (tester) async {
    await pumpGoal(tester);
    await press(tester, LogicalKeyboardKey.keyE);
    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(GoalEditorPage), findsNothing);
    expect(find.byType(GoalScreen), findsOneWidget);

    await press(tester, LogicalKeyboardKey.escape);
    expect(find.byType(GoalScreen), findsNothing);
    expect(find.byType(PlanScreen), findsOneWidget);
  });

  testWidgets('Enter presses nothing in a pane swiped away from', (
    tester,
  ) async {
    await pumpGoal(tester);
    await press(tester, LogicalKeyboardKey.keyU);
    // A goal highlighted on the Goals pane, then off to the Actions pane.
    await press(tester, LogicalKeyboardKey.keyJ);
    expect(
      FocusManager.instance.primaryFocus?.context
          ?.findAncestorWidgetOfExactType<GoalTile>(),
      isNotNull,
    );
    await press(tester, LogicalKeyboardKey.keyA);
    await press(tester, LogicalKeyboardKey.enter);
    expect(find.byType(GoalScreen), findsNothing);
  });

  testWidgets('J and K do nothing in a dialog with no list; Tab goes on', (
    tester,
  ) async {
    await tester.pumpWidget(withHotkeys(const Scaffold()));
    final context = tester.element(find.byType(Scaffold));
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        content: const Text('Sure?'),
        actions: [
          TextButton(onPressed: () {}, child: const Text('No')),
          TextButton(onPressed: () {}, child: const Text('Yes')),
        ],
      ),
    );
    await tester.pumpAndSettle();
    final before = FocusManager.instance.primaryFocus;
    await press(tester, LogicalKeyboardKey.keyJ);
    expect(FocusManager.instance.primaryFocus, before);
    await press(tester, LogicalKeyboardKey.tab);
    expect(FocusManager.instance.primaryFocus, isNot(before));
  });
}
