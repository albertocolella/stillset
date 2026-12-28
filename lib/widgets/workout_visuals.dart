import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'format.dart';

/// One bar per exercise at the top of the workout screen. The filled parts
/// share one gradient across the full width, so the colour moves from light to
/// deep as the workout goes on.
class ExerciseBars extends StatelessWidget {
  const ExerciseBars({super.key, required this.progress, this.gradient});

  /// 0 to 1 for each exercise.
  final List<double> progress;

  /// The colours of work when null.
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.exercisesDone('${progress.where((p) => p >= 1).length}', progress.length),
      child: SizedBox(
        height: 4,
        width: double.infinity,
        child: CustomPaint(painter: _BarsPainter(progress, gradient ?? StillsetGradients.work)),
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
      ..shader = LinearGradient(colors: StillsetColors.set.work).createShader(Offset.zero & size);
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

/// How far the finger has turned the ring, in radians clockwise [from] where
/// it went down. Back, so negative, is more time.
@immutable
class RingTurn {
  const RingTurn({required this.from, required this.by});

  final double from;
  final double by;

  @override
  bool operator ==(Object other) => other is RingTurn && other.from == from && other.by == by;

  @override
  int get hashCode => Object.hash(from, by);
}

/// The big ring: a track, and an arc that grows with [progress], its colours
/// blending across the whole ring. Its centre holds [child].
class ProgressRing extends StatefulWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.colors,
    required this.child,
    this.bare = false,
    this.paused = false,
    this.thumb = false,
    this.turn,
  });

  final double progress;

  /// Start, middle and end of the arc's gradient.
  final List<Color> colors;
  final Widget child;

  /// Only the arc, without the track: to lay over another ring.
  final bool bare;

  /// A halo around the whole ring breathes slowly. With the phone's
  /// animations off there is no halo.
  final bool paused;

  /// A white dot at the end of the arc: the ring can be turned.
  final bool thumb;

  /// While a finger turns it, the ring is a dial with twelve notches, and the
  /// arc is what was added or taken away.
  final RingTurn? turn;

  /// From the centre to the middle of the arc.
  static double radius(Size size) => _RingPainter.radius(size);

  /// How thick the arc is.
  static double stroke(Size size) => _RingPainter._stroke(size);

  @override
  State<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends State<ProgressRing> with SingleTickerProviderStateMixin {
  /// Half a breath.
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
          thumb: widget.thumb,
          turn: widget.turn,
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
  _RingPainter(this.progress, this.colors, {required this.bare, required this.thumb, required this.turn, required this.halo})
      : super(repaint: halo);

  final double progress;
  final List<Color> colors;
  final bool bare;
  final bool thumb;
  final RingTurn? turn;

  /// How bright the halo around the whole ring is, from 0 to 1.
  final Animation<double> halo;

  /// Room around the arc for the halo, and for the dot under the finger.
  static const _room = 12.0;
  static const _strokeShare = 0.075;

  static double _stroke(Size size) => size.shortestSide / 2 * _strokeShare;
  static double radius(Size size) => math.max(0, size.shortestSide / 2 - _room - _stroke(size) / 2);

  /// From the centre to the inner edge of the arc.
  static double innerRadius(Size size) => math.max(0, radius(size) - _stroke(size) / 2);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final stroke = _stroke(size);
    final r = radius(size);
    if (r <= 0) return;
    final rect = Rect.fromCircle(center: c, radius: r);
    Offset at(double angle, double radius) => c + Offset(math.sin(angle), -math.cos(angle)) * radius;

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

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    if (!bare) canvas.drawCircle(c, r, line..color = StillsetColors.surfaceRaised);

    // The gradient stands still and the arc uncovers it, so nothing shifts
    // while it grows. Its colours reach their ends a little inside the ring.
    Paint blended([double opacity = 1]) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withValues(alpha: opacity)
      ..shader = StillsetGradients.of(colors).createShader(rect.deflate(r * 25 / 140));
    void arc(double from, double sweep, Paint paint) => canvas.drawArc(rect, from - math.pi / 2, sweep, false, paint);

    final turn = this.turn;
    if (turn == null) {
      final sweep = progress * 2 * math.pi;
      if (progress > 0) arc(0, sweep, blended());
      if (thumb) canvas.drawCircle(at(sweep, r), r * 5 / 140, Paint()..color = Colors.white);
      return;
    }

    const whole = 2 * math.pi;
    final more = turn.by < 0;
    Paint paint([double opacity = 1]) =>
        more ? blended(opacity) : (line..color = StillsetColors.textTertiary.withValues(alpha: 0.7 * opacity));
    // After a whole turn, the one before stays under it.
    if (turn.by.abs() >= whole) arc(0, whole, paint(.45));
    final rest = turn.by.remainder(whole);
    if (rest.abs() > .01) arc(turn.from, rest, paint());
    final notch = Paint()
      ..color = StillsetColors.textTertiary
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final angle = i * math.pi / 6;
      canvas.drawLine(at(angle, r * 122 / 140), at(angle, r * (i % 3 == 0 ? 113 : 117) / 140), notch);
    }
    canvas.drawCircle(at(turn.from + turn.by, r), r * 17 / 140, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.colors != colors ||
      old.bare != bare ||
      old.thumb != thumb ||
      old.turn != turn;
}

/// The light at the bottom of the workout: work's colour, or the rest's when
/// [rest]. It rises with [progress].
class WorkoutLight extends StatelessWidget {
  const WorkoutLight({super.key, required this.progress, required this.rest});

  final double progress;

  /// 1 in a rest, and down to 0 in its last moments: the work comes back.
  final double rest;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    Widget smooth(double to, int ms, Widget Function(double) builder) => TweenAnimationBuilder(
          tween: Tween<double>(end: to),
          duration: still ? Duration.zero : Duration(milliseconds: ms),
          builder: (_, value, _) => builder(value),
        );
    return IgnorePointer(
      child: smooth(
        0.55 + 1.15 * progress.clamp(0.0, 1.0),
        300,
        (height) => smooth(
          rest.clamp(0.0, 1.0),
          500,
          (rest) => CustomPaint(size: Size.infinite, painter: _LightPainter(height, rest)),
        ),
      ),
    );
  }
}

class _LightPainter extends CustomPainter {
  _LightPainter(this.height, this.rest);

  /// 1 is a little less than half of the screen.
  final double height;
  final double rest;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height * 0.44 * height;
    final area = Rect.fromLTWH(0, size.height - h, size.width, h);
    void light(List<Color> colors, double opacity) {
      if (opacity <= 0) return;
      canvas.drawRect(
        area,
        Paint()
          ..color = Colors.white.withValues(alpha: opacity)
          ..shader = LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            stops: const [0, .27, .61, 1],
            colors: [...colors, colors.last.withValues(alpha: 0)],
          ).createShader(area),
      );
    }

    light(StillsetColors.set.workLight, 1 - rest);
    light(StillsetColors.set.restLight, rest);
  }

  @override
  bool shouldRepaint(_LightPainter old) => old.height != height || old.rest != rest;
}

abstract final class RingColors {
  static List<Color> get work => StillsetColors.set.work;
  static List<Color> get rest => StillsetColors.set.rest;
}
