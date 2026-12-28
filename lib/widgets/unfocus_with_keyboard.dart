import 'package:material_ui/material_ui.dart';

/// Ends the typing when the keyboard is closed. Android's back button hides
/// it but leaves the field focused, with its lime outline.
mixin UnfocusWithKeyboard<T extends StatefulWidget> on State<T>, WidgetsBindingObserver {
  bool _keyboardUp = false;

  /// The fields of this screen.
  List<FocusNode> get typingFields;

  void stopTyping() {
    for (final f in typingFields) {
      f.unfocus();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    final up = View.of(context).viewInsets.bottom > 0;
    if (_keyboardUp && !up) stopTyping();
    _keyboardUp = up;
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
