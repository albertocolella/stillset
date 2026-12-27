import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'format.dart';

/// A [HoldButton] with a way for whoever cannot hold it: let go too early, a
/// line under it leads to [question], which screen readers get at once.
class HoldOrConfirm extends StatefulWidget {
  const HoldOrConfirm({super.key, required this.label, required this.question, required this.onDone});

  final String label;
  final String question;
  final VoidCallback onDone;

  @override
  State<HoldOrConfirm> createState() => _HoldOrConfirmState();
}

class _HoldOrConfirmState extends State<HoldOrConfirm> {
  bool _letGo = false;

  Future<void> _confirm() async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.question),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(
            key: const Key('hold.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(widget.label),
          ),
        ],
      ),
    );
    if (yes == true && mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          HoldButton(
            label: widget.label,
            hint: context.l10n.holdHint,
            onHeld: widget.onDone,
            onTapInstead: _confirm,
            onLetGo: () => setState(() => _letGo = true),
          ),
          if (_letGo)
            TextButton(
              key: const Key('hold.otherWay'),
              onPressed: _confirm,
              style: TextButton.styleFrom(foregroundColor: StillsetColors.textSecondary),
              child: Text(context.l10n.pauseOtherWay, textAlign: TextAlign.center),
            ),
        ],
      );
}

/// A button that acts only when held for a few seconds, filling up meanwhile:
/// for what should be meant, not done on impulse. With a screen reader, or a
/// switch, a tap calls [onTapInstead], which asks to confirm.
class HoldButton extends StatefulWidget {
  const HoldButton({
    super.key,
    required this.label,
    required this.hint,
    required this.onHeld,
    required this.onTapInstead,
    this.onLetGo,
  });

  static const hold = Duration(seconds: 3);

  final String label;

  /// That it must be held, under [label]. Screen readers don't say it: for
  /// them a tap is enough.
  final String hint;
  final VoidCallback onHeld;
  final VoidCallback onTapInstead;

  /// Let go too early; not when the finger was scrolling the page.
  final VoidCallback? onLetGo;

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
      widget.onHeld();
    });

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  double _startY = 0;

  void _down(PointerDownEvent event) {
    _startY = event.position.dy;
    if (MediaQuery.accessibleNavigationOf(context)) return;
    _hold.forward();
  }

  void _up({bool scrolling = false}) {
    if (_hold.status != AnimationStatus.forward) return;
    _hold.reverse();
    if (!scrolling) widget.onLetGo?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      onTap: widget.onTapInstead,
      excludeSemantics: true,
      // Not a tap: the finger may move a little in three seconds, as long as
      // it does not scroll the page.
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerMove: (e) {
          if ((e.position.dy - _startY).abs() > kTouchSlop) _up(scrolling: true);
        },
        onPointerUp: (_) => _up(),
        onPointerCancel: (_) => _up(scrolling: true),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: SizedBox(
            height: 64,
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
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      children: [
                        Text(
                          widget.label,
                          style: StillsetFonts.weight(const TextStyle(fontSize: 18), FontWeight.w600),
                        ),
                        Text(
                          widget.hint,
                          style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
