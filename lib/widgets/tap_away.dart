import 'package:material_ui/material_ui.dart';

/// Ends the typing, and closes the keyboard, with a tap on an empty part of
/// the screen. Buttons, fields and lists under the finger come first: the tap
/// gets here only when nothing else takes it.
class TapAwayEndsTyping extends StatelessWidget {
  const TapAwayEndsTyping({super.key, required this.child});

  final Widget child;

  static void _endTyping() {
    final focus = FocusManager.instance.primaryFocus;
    if (focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) focus!.unfocus();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: _endTyping,
        child: child,
      );
}
