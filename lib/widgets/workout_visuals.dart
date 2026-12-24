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

/// The big ring: a dark track, and a gradient arc that
/// grows with [progress]. Its centre holds [child].
class ProgressRing extends StatefulWidget {
  const ProgressRing({super.key, required this.progress, required this.colors, required this.child, this.bare = false, this.paused = false});

  final double progress;

  /// Start, middle and end of the arc's gradient.
  final List<Color> colors;
  final Widget child;

  /// Only the arc, without the disc and the track: to lay over another ring.
  final bool bare;

  /// The arc loses its light, and a halo around the whole ring breathes
  /// slowly. With the phone's animations off there is no halo.
  final bool paused;

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing> with SingleTickerProviderStateMixin {
  /// Half a breath, as long as the first-run guide's halo.
  late final _breath = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));
  late final _halo = CurvedAnimation(parent: _breath, curve: Curves.easeInOut);

  @override
  void dispose() {
    _halo.dispose();
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.paused && !still) {
      if (!_breath.isAnimating) _breath.repeat(reverse: true);
    } else if (_breath.isAnimating || _breath.value > 0) {
      // From dark again at the next pause.
      _breath.value = 0;
    }
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _RingPainter(
          widget.progress.clamp(0.0, 1.0),
          widget.colors,
          bare: widget.bare,
          glow: !widget.paused,
          halo: _halo,
        ),
        // With large text, long times or in a small ring, what it holds
        // shrinks to stay inside the arc.
        child: LayoutBuilder(
          builder: (context, box) {
            final inner = 2 * _RingPainter.innerRadius(box.biggest);
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: inner * .84, maxHeight: inner * .8),
                child: FittedBox(fit: BoxFit.scaleDown, child: widget.child),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.progress, this.colors, {required this.bare, required this.glow, required this.halo}) : super(repaint: halo);

  final double progress;
  final List<Color> colors;
  final bool bare;
  final bool glow;

  /// How bright the halo around the whole ring is, from 0 to 1.
  final Animation<double> halo;

  /// Room around the arc for its glow.
  static const _glowRoom = 12.0;
  static const _strokeShare = 0.075;

  /// From the centre to the inner edge of the arc.
  static double innerRadius(Size size) => math.max(0, size.shortestSide / 2 * (1 - _strokeShare) - _glowRoom);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.shortestSide / 2;

    final stroke = outer * _strokeShare;
    final r = outer - _glowRoom - stroke / 2;
    final rect = Rect.fromCircle(center: c, radius: r);

    if (halo.value > 0) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke * 1.8
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
          ..color = colors[1].withValues(alpha: 0.6 * halo.value),
      );
    }

    // Inner disc and track.
    if (!bare) {
      canvas.drawCircle(c, r - stroke / 2, Paint()..color = const Color(0xFF111113));
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..color = StillsetColors.surfaceRaised,
      );
    }
    if (progress <= 0) return;

    final sweep = progress * 2 * math.pi;
    // The gradient spans the arc only and goes out and back, so both ends of
    // the arc share the first colour: when the arc closes into a full ring
    // its two ends meet without a seam. A small lead on each side keeps the
    // round caps inside the gradient; it shrinks to nothing as the ring fills,
    // so the shading never jumps.
    final lead = math.min(0.25, (2 * math.pi - sweep) / 2);
    final shader = SweepGradient(
      startAngle: 0,
      endAngle: math.max(sweep + 2 * lead, 0.001),
      colors: [...colors, ...colors.reversed.skip(1)],
      transform: GradientRotation(-math.pi / 2 - lead),
    ).createShader(rect);

    // Soft glow under the arc.
    if (glow) {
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
    }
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
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.colors != colors || old.bare != bare || old.glow != glow;
}

abstract final class RingColors {
  static const work = [StillsetColors.workLight, StillsetColors.work, StillsetColors.workDeep];
  static const rest = [StillsetColors.restLight, StillsetColors.rest, StillsetColors.restDeep];
}
