import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Up and Down, with Shift or without, in any text field under it --
/// every dialog's, sheet's and page's: the cursor goes to the line drawn
/// above or below, a long paragraph's wrapped lines each one of them; on
/// the first line Up goes to the start, on the last Down to the end.
///
/// That's what the app does on Windows and Android already. In a browser
/// Flutter leaves these keys to the page's hidden text box, which doesn't
/// wrap where the app draws its lines -- so Up anywhere in a paragraph went
/// to the start of the note. Here the app takes them back, as it does Left
/// and Right with Ctrl, moving by the lines it laid out.
///
/// Nearer the focus than [DefaultTextEditingShortcuts], so it wins; where
/// focus isn't in a text field nothing takes the intent and the key goes
/// on as before (to [Hotkeys], scrolling the list).
class VisibleLineArrows extends StatelessWidget {
  const VisibleLineArrows({super.key, required this.child});

  final Widget child;

  static const shortcuts = <ShortcutActivator, Intent>{
    SingleActivator(
      LogicalKeyboardKey.arrowUp,
    ): ExtendSelectionVerticallyToAdjacentLineIntent(
      forward: false,
      collapseSelection: true,
    ),
    SingleActivator(
      LogicalKeyboardKey.arrowDown,
    ): ExtendSelectionVerticallyToAdjacentLineIntent(
      forward: true,
      collapseSelection: true,
    ),
    SingleActivator(
      LogicalKeyboardKey.arrowUp,
      shift: true,
    ): ExtendSelectionVerticallyToAdjacentLineIntent(
      forward: false,
      collapseSelection: false,
    ),
    SingleActivator(
      LogicalKeyboardKey.arrowDown,
      shift: true,
    ): ExtendSelectionVerticallyToAdjacentLineIntent(
      forward: true,
      collapseSelection: false,
    ),
  };

  @override
  Widget build(BuildContext context) => Shortcuts(
    debugLabel: 'Visible line arrows',
    shortcuts: shortcuts,
    child: child,
  );
}
