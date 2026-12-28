import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'launch_ring.dart';
import 'ring_glow.dart';
import 'week_ring.dart';
import 'workout_visuals.dart';

/// The first gesture of the app: a dim ring that breathes, and lights up where
/// a finger goes along it. From any point, either way, in one go
/// or more: once all of it is lit, [onDone]. A white dot shows where to begin,
/// and then where the finger left.
class FirstTurn extends StatefulWidget {
  const FirstTurn({super.key, required this.label, required this.onDone});

  /// For screen readers, that have a button in its place.
  final String label;
  final VoidCallback onDone;

  @override
  State<FirstTurn> createState() => _FirstTurnState();
}

class _FirstTurnState extends State<FirstTurn> with TickerProviderStateMixin {
  /// The ring in small parts, true where the finger has been.
  final _seen = List.filled(_parts, false);
  static const _parts = 120;
  static const _part = 2 * math.pi / _parts;

  late final _breath = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  // The launch screen leaves the ring lit: it goes dim here.
  late final _dim = AnimationController(vsync: this, duration: const Duration(milliseconds: 900), value: 1);
  late final _hint = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final _end = AnimationController(vsync: this, duration: const Duration(milliseconds: 650));
  bool _opened = false;
  int? _pointer;
  double _at = 0;
  double _moved = 0;
  int _ticks = 0;

  bool get _still => MediaQuery.disableAnimationsOf(context);

  @override
  void initState() {
    super.initState();
    _end.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) widget.onDone();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_opened) {
      _opened = true;
      final launch = _still ? null : LaunchRing.end(context);
      if (launch != null) {
        _dim.value = 0;
        launch.then((_) {
          if (mounted) _dim.forward();
        });
      }
    }
    if (_still) {
      _breath.value = .5;
    } else if (!_breath.isAnimating) {
      _breath.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    _dim.dispose();
    _hint.dispose();
    _end.dispose();
    super.dispose();
  }

  Offset _fromCentre(Offset local) => local - context.size!.center(Offset.zero);
  static double _angle(Offset d) => math.atan2(d.dx, -d.dy) % (2 * math.pi);

  bool _onRing(Offset local) => (_fromCentre(local).distance - ProgressRing.radius(context.size!)).abs() < 34;

  void _down(PointerDownEvent e) {
    if (_pointer != null || _end.value > 0 || _end.isAnimating || !_onRing(e.localPosition)) return;
    _pointer = e.pointer;
    _moved = 0;
    _hint.reset();
    setState(() => _at = _angle(_fromCentre(e.localPosition)));
  }

  void _move(PointerMoveEvent e) {
    if (e.pointer != _pointer) return;
    final d = _fromCentre(e.localPosition);
    // Across the middle it is not a turn.
    if (d.distance < ProgressRing.radius(context.size!) * .35) return;
    final now = _angle(d);
    final by = math.atan2(math.sin(now - _at), math.cos(now - _at));
    final steps = (by.abs() / (_part / 2)).ceil();
    for (var i = 0; i <= steps; i++) {
      _seen[((_at + by * i / math.max(1, steps)) % (2 * math.pi)) ~/ _part % _parts] = true;
    }
    _moved += by.abs();
    setState(() => _at = now);
    final share = _seen.where((s) => s).length / _parts;
    final ticks = (share * 12).floor();
    if (ticks != _ticks) {
      _ticks = ticks;
      HapticFeedback.selectionClick();
    }
    // The last bit goes by itself.
    if (share > .97) _finish();
  }

  void _finish() {
    if (_end.isAnimating || _end.isCompleted) return;
    HapticFeedback.mediumImpact();
    _seen.fillRange(0, _parts, true);
    _pointer = null;
    setState(() {});
    _still ? widget.onDone() : _end.forward();
  }

  void _up(PointerEvent e) {
    if (e.pointer != _pointer || !mounted) return;
    setState(() => _pointer = null);
    // Only a tap: the dot shows which way to go.
    if (_moved < .1 && !_still) _hint.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.label,
        onTap: _finish,
        excludeSemantics: true,
        child: RawGestureDetector(
          excludeFromSemantics: true,
          gestures: {
            RingTouch: GestureRecognizerFactoryWithHandlers<RingTouch>(() => RingTouch(_onRing), (_) {}),
          },
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: _down,
            onPointerMove: _move,
            onPointerUp: _up,
            onPointerCancel: _up,
            child: AspectRatio(
              aspectRatio: 1,
              child: AnimatedBuilder(
                animation: Listenable.merge([_breath, _dim, _hint, _end]),
                builder: (context, _) => CustomPaint(
                  painter: _FirstTurnPainter(
                    seen: _seen,
                    at: _at,
                    held: _pointer != null,
                    breath: Curves.easeInOut.transform(_breath.value),
                    dim: Curves.easeInOut.transform(_dim.value),
                    hint: _hint.value,
                    end: _end.value,
                  ),
                  child: _pointer != null || _hint.isAnimating || _end.value > 0
                      ? null
                      : Opacity(opacity: _dim.value, child: RingStart(at: _at)),
                ),
              ),
            ),
          ),
        ),
      );
}

class _FirstTurnPainter extends CustomPainter {
  _FirstTurnPainter({
    required this.seen,
    required this.at,
    required this.held,
    required this.breath,
    required this.dim,
    required this.hint,
    required this.end,
  });

  final List<bool> seen;
  final double at;
  final bool held;

  /// How bright the halo is, from 0 to 1.
  final double breath;

  /// From 0, the ring as the launch screen leaves it, to 1.
  final double dim;

  /// The way of the dot that shows what to do; 0 and 1 for none.
  final double hint;

  /// From 0 to 1 once the ring is whole.
  final double end;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = ProgressRing.radius(size);
    if (r <= 0) return;
    final stroke = ProgressRing.stroke(size);
    final rect = Rect.fromCircle(center: c, radius: r);
    Paint ring(List<Color> colors, [double opacity = 1]) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: opacity)
      ..shader = StillsetGradients.of(colors).createShader(rect.deflate(r * 25 / 140));
    void halo(Color color, double opacity, [double wide = 1.8]) => canvas.drawCircle(
          c,
          r,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = stroke * wide
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
            ..color = color.withValues(alpha: opacity),
        );
    void dot(double angle, double radius, double opacity) => canvas.drawCircle(
          c + Offset(math.sin(angle), -math.cos(angle)) * r,
          radius * r / 140,
          Paint()..color = Colors.white.withValues(alpha: opacity),
        );

    final work = StillsetColors.set.work;
    if (end == 0 && !held) halo(work[1], .45 * breath * dim);
    if (end > 0) halo(work[1], .75 * math.sin(math.pi * end), 1.8 + 2 * end);
    canvas.drawCircle(c, r, ring(work, 1 - (.78 - .16 * (held ? 0 : breath)) * dim));

    final n = seen.length;
    final part = 2 * math.pi / n;
    if (seen.every((s) => s)) {
      canvas.drawCircle(c, r, ring(work));
    } else {
      for (var i = 0; i < n; i++) {
        // From the first part of each stretch to its last.
        if (!seen[i] || seen[(i - 1 + n) % n]) continue;
        var k = 1;
        while (seen[(i + k) % n]) {
          k++;
        }
        canvas.drawArc(rect, i * part - math.pi / 2, k * part, false, ring(work));
      }
    }
    if (held) dot(at, 17, 1);
    if (hint > 0 && hint < 1) {
      dot(at + math.pi / 2 * Curves.easeInOut.transform(hint), 13, math.min(1, 4 * math.min(hint, 1 - hint)));
    }
  }

  @override
  bool shouldRepaint(_FirstTurnPainter old) => true;
}
