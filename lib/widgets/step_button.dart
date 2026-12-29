import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// A round − or +: a tap is one step, and held down it goes on by itself,
/// first slowly, then with large steps.
class StepButton extends StatefulWidget {
  const StepButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onStep,
    this.onHeld,
    this.onHoldEnd,
    this.size = 40,
    this.disabledColor,
  });

  final IconData icon;
  final String tooltip;

  /// One step. Null when there is nowhere to go.
  final VoidCallback? onStep;

  /// One step while held down, a large one when it has been for a while.
  /// Without it, [onStep].
  final void Function(bool large)? onHeld;

  /// The finger is up again, or there is nowhere left to go.
  final VoidCallback? onHoldEnd;
  final double size;
  final Color? disabledColor;

  /// Steps before they get large.
  static const slowSteps = 10;
  static const every = Duration(milliseconds: 90);

  @override
  State<StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<StepButton> {
  Timer? _timer;
  int _steps = 0;

  void _start() {
    _timer?.cancel();
    _steps = 0;
    _timer = Timer.periodic(StepButton.every, (_) => _step());
    _step();
  }

  void _step() {
    final step = widget.onStep;
    if (step == null) return _stop();
    HapticFeedback.selectionClick();
    final held = widget.onHeld;
    held == null ? step() : held(_steps >= StepButton.slowSteps);
    _steps++;
  }

  void _stop() {
    if (_timer == null) return;
    _timer!.cancel();
    _timer = null;
    widget.onHoldEnd?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        onLongPressStart: widget.onStep == null ? null : (_) => _start(),
        onLongPressEnd: (_) => _stop(),
        onLongPressCancel: _stop,
        // Its name is for screen readers: shown on a long press, it would take
        // the gesture.
        child: TooltipTheme(
          data: const TooltipThemeData(triggerMode: TooltipTriggerMode.manual),
          child: IconButton(
            tooltip: widget.tooltip,
            onPressed: widget.onStep,
            style: IconButton.styleFrom(
              backgroundColor: StillsetColors.surfaceRaised,
              disabledBackgroundColor: widget.disabledColor,
              fixedSize: Size.square(widget.size),
              minimumSize: Size.square(widget.size),
            ),
            icon: Icon(widget.icon, size: 20),
          ),
        ),
      );
}
