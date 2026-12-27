import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// A button that acts only when held for a few seconds, filling up meanwhile:
/// for what should be meant, not done on impulse. With a screen reader, or a
/// switch, a tap calls [onTapInstead], which asks to confirm.
class HoldButton extends StatefulWidget {
  const HoldButton({
    super.key,
    required this.label,
    required this.onHeld,
    required this.onTapInstead,
    this.onLetGo,
    this.semanticLabel,
  });

  static const hold = Duration(seconds: 3);

  final String label;

  /// Null while it can't be used yet.
  final VoidCallback? onHeld;
  final VoidCallback onTapInstead;

  /// Let go too early.
  final VoidCallback? onLetGo;

  /// Said by screen readers in place of [label], which speaks of holding.
  final String? semanticLabel;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> with SingleTickerProviderStateMixin {
  // The time is the point: it stays whole with the animations turned off.
  late final AnimationController _hold = AnimationController(
    vsync: this,
    duration: HoldButton.hold,
    reverseDuration: const Duration(milliseconds: 300),
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      HapticFeedback.mediumImpact();
      widget.onHeld?.call();
    });

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _down() {
    if (MediaQuery.accessibleNavigationOf(context)) return;
    _hold.forward();
  }

  void _up() {
    if (_hold.status != AnimationStatus.forward) return;
    _hold.reverse();
    widget.onLetGo?.call();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onHeld != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      onTap: enabled ? widget.onTapInstead : null,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        // Not a tap: the finger may move a little in three seconds.
        child: Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: enabled ? (_) => _down() : null,
          onPointerUp: (_) => _up(),
          onPointerCancel: (_) => _up(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(30),
            child: SizedBox(
              height: 60,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  const ColoredBox(color: StillsetColors.surfaceRaised),
                  AnimatedBuilder(
                    animation: _hold,
                    builder: (context, _) => FractionallySizedBox(
                      alignment: AlignmentDirectional.centerStart,
                      widthFactor: _hold.value,
                      child: ColoredBox(color: StillsetColors.rest.withValues(alpha: 0.5)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.label,
                          style: StillsetFonts.weight(const TextStyle(fontSize: 18), FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
