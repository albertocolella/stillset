import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'workout_visuals.dart';

/// The blend of the workout's ring, as bright as [alphas] say at [stops]:
/// shares of a turn, clockwise from [start].
void paintRingLight(
  Canvas canvas,
  Size size,
  List<Color> colors, {
  required List<double> alphas,
  required List<double> stops,
  double start = 0,
}) {
  final c = size.center(Offset.zero);
  final r = ProgressRing.radius(size);
  final u = r / 140;
  final rect = Rect.fromCircle(center: c, radius: r);
  canvas.saveLayer(rect.inflate(20 * u), Paint());
  canvas.drawCircle(
    c,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13 * u
      ..shader = StillsetGradients.of(colors).createShader(rect.deflate(25 * u)),
  );
  canvas.translate(c.dx, c.dy);
  canvas.rotate(start - math.pi / 2);
  final round = Rect.fromCircle(center: Offset.zero, radius: r + 20 * u);
  canvas.drawRect(
    round,
    Paint()
      ..blendMode = BlendMode.dstIn
      ..shader = SweepGradient(
        colors: [for (final a in alphas) Colors.white.withValues(alpha: a)],
        stops: stops,
      ).createShader(round),
  );
  canvas.restore();
}

/// The white dot at [at], larger under a finger.
void paintRingDot(Canvas canvas, Size size, double at, {required bool held}) {
  final r = ProgressRing.radius(size);
  final u = r / 140;
  final dot = size.center(Offset.zero) + Offset(math.sin(at), -math.cos(at)) * r;
  canvas.drawCircle(
    dot + Offset(0, u),
    (held ? 17 : 11) * u,
    Paint()
      ..color = const Color(0xAA000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );
  canvas.drawCircle(dot, (held ? 17 : 11) * u, Paint()..color = Colors.white);
}

/// The light on the ring: the white dot and the two ends around it. The end
/// ahead goes with the finger, the one behind comes after.
@immutable
class RingGlow {
  const RingGlow(this.from, this.at, this.to);
  const RingGlow.still(this.at, double half)
      : from = at - half,
        to = at + half;

  final double from;
  final double at;
  final double to;

  /// How long it takes to go most of the way, in seconds.
  static const _ahead = .05;
  static const _behind = .28;

  RingGlow towards(double target, double half, double seconds) {
    double move(double x, double goal, double time) => goal + (x - goal) * math.exp(-seconds / time);
    final first = target - half;
    final last = target + half;
    var a = move(from, first, first < from ? _ahead : _behind);
    var b = move(to, last, last > to ? _ahead : _behind);
    // However fast the finger is, the light does not reach its own tail.
    const most = 2 * math.pi * .94;
    if (b - a > most) {
      if (last - b < a - first) {
        b = a + most;
      } else {
        a = b - most;
      }
    }
    return RingGlow(a, move(at, target, .03), b);
  }

  /// The blend of the ring where the light is: full around the dot, fading
  /// out to both ends. The farther an end is, the longer it fades.
  void paint(Canvas canvas, Size size, List<Color> colors) {
    if (to - from <= .01) return;
    const whole = 2 * math.pi;
    final before = (at - from) * .8;
    final after = (to - at) * .8;
    paintRingLight(
      canvas,
      size,
      colors,
      start: from,
      alphas: const [0, .35, 1, 1, .35, 0, 0],
      stops: [
        0,
        before * .5 / whole,
        before / whole,
        (to - from - after) / whole,
        (to - from - after * .5) / whole,
        (to - from) / whole,
        1,
      ],
    );
  }

  bool isAt(double target, double half) =>
      (at - target).abs() < .003 && (from - target + half).abs() < .003 && (to - target - half).abs() < .003;
}
