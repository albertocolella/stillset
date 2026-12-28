import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'format.dart';
import 'week_ring.dart';
import 'workout_visuals.dart';

/// One of two or three answers, chosen by turning the workout's ring. Each has
/// an equal share of it, the first one around the top, and its words inside,
/// that light up as the finger passes. Nothing is chosen until it is touched.
/// A tap on the words chooses them too.
class ChoiceRing<T> extends StatefulWidget {
  const ChoiceRing({super.key, required this.options, required this.chosen, required this.onChanged, this.width = 300});

  final Map<T, String> options;
  final T? chosen;
  final ValueChanged<T> onChanged;
  final double width;

  @override
  State<ChoiceRing<T>> createState() => _ChoiceRingState<T>();
}

class _ChoiceRingState<T> extends State<ChoiceRing<T>> {
  static const _whole = 2 * math.pi;

  int? _pointer;

  /// Where the light is, clockwise from the top. It goes on past a whole turn,
  /// so that it always moves the short way round.
  late double _at = _shareOf(widget.chosen) ?? 0;

  List<T> get _values => widget.options.keys.toList();

  double? _shareOf(T? value) => value == null ? null : _values.indexOf(value) / _values.length * _whole;

  Offset _fromCentre(Offset local) => local - Size.square(widget.width).center(Offset.zero);

  bool _onRing(Offset local) =>
      (_fromCentre(local).distance - ProgressRing.radius(Size.square(widget.width))).abs() <= 32;

  void _goTo(double angle) {
    final by = angle - _at;
    _at += math.atan2(math.sin(by), math.cos(by));
  }

  void _choose(T value) {
    if (value == widget.chosen) return;
    HapticFeedback.selectionClick();
    widget.onChanged(value);
  }

  void _follow(Offset local) {
    final d = _fromCentre(local);
    final angle = math.atan2(d.dx, -d.dy);
    setState(() => _goTo(angle));
    final n = _values.length;
    _choose(_values[(angle / _whole * n).round() % n]);
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null || !_onRing(e.localPosition)) return;
    _pointer = e.pointer;
    _follow(e.localPosition);
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer == _pointer) _follow(e.localPosition);
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer) return;
    setState(() {
      _pointer = null;
      // To the middle of the answer it is on.
      _goTo((_at / _whole * _values.length).round() / _values.length * _whole);
    });
  }

  @override
  Widget build(BuildContext context) {
    final u = ProgressRing.radius(Size.square(widget.width)) / 140;
    final n = _values.length;
    final held = _pointer != null;
    final still = MediaQuery.disableAnimationsOf(context);

    Widget words(int i) {
      final value = _values[i];
      final on = value == widget.chosen;
      final angle = i / n * _whole;
      // Two that stand side by side have less room than one alone.
      final alone = math.sin(angle).abs() < .1;
      final size = alone ? Size(156 * u, 52 * u) : Size(104 * u, 76 * u);
      final centre = Offset(math.sin(angle), -math.cos(angle)) * 74 * u + Size.square(widget.width).center(Offset.zero);
      final text = widget.options[value]!;
      return Positioned.fromRect(
        rect: Rect.fromCenter(center: centre, width: size.width, height: size.height),
        child: Semantics(
          inMutuallyExclusiveGroup: true,
          checked: on,
          button: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              setState(() => _goTo(angle));
              _choose(value);
            },
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: size.width),
                  child: AnimatedDefaultTextStyle(
                    duration: Duration(milliseconds: still ? 0 : 150),
                    textAlign: TextAlign.center,
                    style: StillsetFonts.weight(
                      DefaultTextStyle.of(context).style.copyWith(
                            fontSize: text.length > 16 ? 14 : 20,
                            height: 1.25,
                            color: on
                                ? StillsetColors.work
                                : widget.chosen == null
                                    ? StillsetColors.textPrimary
                                    : StillsetColors.textSecondary,
                          ),
                      FontWeight.w600,
                    ),
                    child: Text(text),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox.square(
      dimension: widget.width,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: Stack(
          children: [
            Positioned.fill(
              child: RawGestureDetector(
                excludeFromSemantics: true,
                gestures: {
                  // The page does not scroll with a finger that turns the ring.
                  RingTouch: GestureRecognizerFactoryWithHandlers<RingTouch>(() => RingTouch(_onRing), (_) {}),
                },
                child: Listener(
                  key: const Key('ring.choice'),
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _down,
                  onPointerMove: _move,
                  onPointerUp: _up,
                  onPointerCancel: _up,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: _at),
                    duration: Duration(milliseconds: still ? 0 : held ? 60 : 260),
                    curve: Curves.easeOut,
                    builder: (context, at, _) => CustomPaint(
                      painter: _ChoicePainter(
                        at: widget.chosen == null ? null : at,
                        share: 1 / n,
                        held: held,
                        colors: StillsetColors.set.work,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (widget.chosen == null)
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    // Between the words above and the two below.
                    alignment: Alignment(0, n == 3 ? -.16 : 0),
                    child: Text(
                      context.l10n.turnTheRing,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                    ),
                  ),
                ),
              ),
            for (var i = 0; i < n; i++) words(i),
          ],
        ),
      ),
    );
  }
}

class _ChoicePainter extends CustomPainter {
  _ChoicePainter({required this.at, required this.share, required this.held, required this.colors});

  final double? at;

  /// How much of the ring one answer has.
  final double share;
  final bool held;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = ProgressRing.radius(size);
    if (r <= 0) return;
    final u = r / 140;
    Paint stroke() => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13 * u
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, stroke()..color = StillsetColors.surfaceRaised);
    final at = this.at;
    if (at == null) return;
    final rect = Rect.fromCircle(center: c, radius: r);
    final sweep = share * 2 * math.pi;
    canvas.drawArc(
      rect,
      at - math.pi / 2 - sweep / 2,
      sweep,
      false,
      stroke()..shader = StillsetGradients.of(colors).createShader(rect.deflate(25 * u)),
    );
    final dot = c + Offset(math.sin(at), -math.cos(at)) * r;
    canvas.drawCircle(
      dot + Offset(0, u),
      (held ? 17 : 11) * u,
      Paint()
        ..color = const Color(0xAA000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawCircle(dot, (held ? 17 : 11) * u, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_ChoicePainter old) =>
      old.at != at || old.held != held || old.share != share || old.colors != colors;
}
