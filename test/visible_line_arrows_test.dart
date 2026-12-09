import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:time_tracker_client/widgets/visible_line_arrows.dart';

void main() {
  // One paragraph, no line breaks, wrapping over several drawn lines.
  final text = List.filled(12, 'word').join(' ');

  /// A narrow note field in a dialog. [asBrowser] puts over it what a
  /// browser's [DefaultTextEditingShortcuts] do: Up and Down left to the
  /// page's own text box, which here moves nothing.
  Future<TextEditingController> open(
    WidgetTester tester, {
    bool asBrowser = true,
  }) async {
    final controller = TextEditingController(text: text);
    addTearDown(controller.dispose);
    Widget field = Center(
      child: SizedBox(
        width: 200,
        child: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 8,
          minLines: 4,
        ),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) {
          Widget app = VisibleLineArrows(child: child!);
          if (asBrowser) {
            app = Shortcuts(
              shortcuts: const {
                SingleActivator(LogicalKeyboardKey.arrowUp):
                    DoNothingAndStopPropagationTextIntent(),
                SingleActivator(LogicalKeyboardKey.arrowDown):
                    DoNothingAndStopPropagationTextIntent(),
                SingleActivator(LogicalKeyboardKey.arrowUp, shift: true):
                    DoNothingAndStopPropagationTextIntent(),
                SingleActivator(LogicalKeyboardKey.arrowDown, shift: true):
                    DoNothingAndStopPropagationTextIntent(),
              },
              child: app,
            );
          }
          return app;
        },
        home: Scaffold(body: Dialog(child: field)),
      ),
    );
    await tester.pump();
    return controller;
  }

  int lineOf(WidgetTester tester, int offset) {
    final editable = tester
        .state<EditableTextState>(find.byType(EditableText))
        .renderEditable;
    final rect = editable.getLocalRectForCaret(TextPosition(offset: offset));
    return (rect.center.dy / editable.preferredLineHeight).floor();
  }

  for (final asBrowser in [true, false]) {
    final where = asBrowser ? 'in a browser' : 'on Windows';

    testWidgets('Up goes up one drawn line, not to the start, $where', (
      tester,
    ) async {
      final controller = await open(tester, asBrowser: asBrowser);
      final end = text.length;
      controller.selection = TextSelection.collapsed(offset: end);
      await tester.pump();
      final lastLine = lineOf(tester, end);
      expect(lastLine, inInclusiveRange(3, 7), reason: 'wraps, fits');

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      final up = controller.selection.baseOffset;
      expect(up, isNot(0));
      expect(lineOf(tester, up), lastLine - 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(controller.selection.baseOffset, end);
    });

    testWidgets('Shift+Up selects back one drawn line, $where', (tester) async {
      final controller = await open(tester, asBrowser: asBrowser);
      final end = text.length;
      controller.selection = TextSelection.collapsed(offset: end);
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
      final selection = controller.selection;
      expect(selection.baseOffset, end);
      expect(selection.extentOffset, isNot(0));
      expect(lineOf(tester, selection.extentOffset), lineOf(tester, end) - 1);
    });
  }

  testWidgets('Up on the first drawn line goes to the start', (tester) async {
    final controller = await open(tester);
    controller.selection = const TextSelection.collapsed(offset: 6);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(controller.selection.baseOffset, 0);
  });

  testWidgets('Up outside a text field goes on to what else takes it', (
    tester,
  ) async {
    var heard = 0;
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Focus(
          onKeyEvent: (_, event) {
            if (event is KeyDownEvent) heard++;
            return KeyEventResult.handled;
          },
          child: VisibleLineArrows(
            child: Focus(focusNode: focus, autofocus: true, child: Text('x')),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(heard, 1);
  });
}
