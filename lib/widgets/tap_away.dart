import 'package:flutter/gestures.dart' show kTouchSlop;
import 'package:material_ui/material_ui.dart';

/// Ends the typing, and closes the keyboard, with a tap anywhere outside the
/// text field: a switch or a button too, which still gets that same tap. A
/// tap in another text field moves the typing there, and scrolling leaves
/// the keyboard open.
///
/// What belongs to a field without being in it goes in a [TextFieldTapRegion].
class TapAwayEndsTyping extends StatefulWidget {
  const TapAwayEndsTyping({super.key, required this.child});

  final Widget child;

  @override
  State<TapAwayEndsTyping> createState() => _TapAwayEndsTypingState();
}

class _TapAwayEndsTypingState extends State<TapAwayEndsTyping> {
  /// Where the finger went down, to tell a tap from a scroll.
  Offset? _down;

  // Text fields look up here for what to do with a tap outside them.
  late final _actions = <Type, Action<Intent>>{
    EditableTextTapOutsideIntent: CallbackAction<EditableTextTapOutsideIntent>(
      onInvoke: (intent) {
        _down = intent.pointerDownEvent.position;
        return null;
      },
    ),
    EditableTextTapUpOutsideIntent: CallbackAction<EditableTextTapUpOutsideIntent>(
      onInvoke: (intent) {
        final down = _down;
        _down = null;
        if (down != null && (intent.pointerUpEvent.position - down).distance <= kTouchSlop) {
          intent.focusNode.unfocus();
        }
        return null;
      },
    ),
  };

  @override
  Widget build(BuildContext context) => Actions(actions: _actions, child: widget.child);
}
