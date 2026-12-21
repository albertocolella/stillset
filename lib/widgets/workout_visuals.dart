import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'format.dart';

/// One bar per exercise at the top of the workout screen. The filled parts
/// share one gradient across the full width, so the colour moves from lime to
/// green as the workout goes on.
class ExerciseBars extends StatelessWidget {
  const ExerciseBars({super.key, required this.progress, this.gradient = StillsetGradients.work});

  /// 0 to 1 for each exercise.
  final List<double> progress;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.exercisesDone('${progress.where((p) => p >= 1).length}', progress.length),
      child: SizedBox(
        height: 4,
        width: double.infinity,
        child: CustomPaint(painter: _BarsPainter(progress, gradient)),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.progress, this.gradient);

  final List<double> progress;
  final Gradient gradient;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress.isEmpty) return;
    const gap = 6.0;
    final n = progress.length;
    final w = (size.width - gap * (n - 1)) / n;
    final track = Paint()..color = StillsetColors.surfaceRaised;
    final fill = Paint()
      ..shader = LinearGradient(colors: [
        StillsetColors.workLight,
        StillsetColors.work,
        StillsetColors.workDeep,
      ]).createShader(Offset.zero & size);
    final radius = Radius.circular(size.height / 2);
    for (var i = 0; i < n; i++) {
      final x = i * (w + gap);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 0, w, size.height), radius), track);
      final p = progress[i].clamp(0.0, 1.0);
      if (p > 0) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 0, w * p, size.height), radius), fill);
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.progress.toString() != progress.toString();
}

/// The big ring: tick marks outside, a dark track, and a gradient arc that
/// grows with [progress]. Its centre holds [child].
class ProgressRing extends StatelessWidget {
  const ProgressRing({super.key, required this.progress, required this.colors, required this.child});

  final double progress;

  /// Start, middle and end of the arc's gradient.
  final List<Color> colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _RingPainter(progress.clamp(0.0, 1.0), colors),
        child: Center(child: child),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.colors);

  final double progress;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.shortestSide / 2;

    // Tick marks.
    final tick = Paint()
      ..color = StillsetColors.border
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 60; i++) {
      final a = i / 60 * 2 * math.pi;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * (outer - 2), c + d * (outer - 8), tick);
    }

    final stroke = outer * 0.075;
    final r = outer - 16 - stroke / 2;
    final rect = Rect.fromCircle(center: c, radius: r);

    // Inner disc and track.
    canvas.drawCircle(c, r - stroke / 2, Paint()..color = const Color(0xFF111113));
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = StillsetColors.surfaceRaised,
    );
    if (progress <= 0) return;

    final sweep = progress * 2 * math.pi;
    // The gradient spans the arc only, so it always runs from the first colour
    // to the last; the small lead keeps the round start cap in the first one.
    const lead = 0.25;
    // A full ring has no start or end, so its gradient goes out and back to
    // avoid a seam at the top.
    final full = progress >= 0.999;
    final shader = (full
            ? SweepGradient(
                colors: [...colors, ...colors.reversed.skip(1)],
                transform: const GradientRotation(-math.pi / 2),
              )
            : SweepGradient(
                startAngle: 0,
                endAngle: sweep + lead,
                colors: colors,
                transform: const GradientRotation(-math.pi / 2 - lead),
              ))
        .createShader(rect);

    // Soft glow under the arc.
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke * 1.8
        ..strokeCap = StrokeCap.round
        ..shader = shader
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
        ..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = shader,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.colors != colors;
}

abstract final class RingColors {
  static const work = [StillsetColors.workLight, StillsetColors.work, StillsetColors.workDeep];
  static const rest = [StillsetColors.restLight, StillsetColors.rest, StillsetColors.restDeep];
  static const pause = [Color(0xFFFFD58A), StillsetColors.pause, Color(0xFFFF8A3D)];
}
