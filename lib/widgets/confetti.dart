import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// One burst of confetti shot from just off the bottom-left corner towards
/// the top right, like an invisible party popper. It plays once, about two
/// seconds, then leaves nothing behind. It never takes touches.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.pieces = 50, this.seed});

  final int pieces;

  /// Fixed seed for tests and screenshots.
  final int? seed;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..forward();
  late final List<_Piece> _pieces = _Piece.burst(widget.pieces, Random(widget.seed));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => _controller.isCompleted
          ? const SizedBox.expand()
          : CustomPaint(size: Size.infinite, painter: _ConfettiPainter(_pieces, _controller.value)),
    ),
  );
}

class _Piece {
  _Piece(this.angle, this.speed, this.spin, this.turn, this.color, this.square, this.delay);

  /// Direction, radians from straight up towards the right.
  final double angle;

  /// Fraction of the screen height travelled in the first second.
  final double speed;
  final double spin;
  final double turn;
  final Color color;
  final bool square;

  /// Start delay, as a fraction of the whole animation.
  final double delay;

  static List<Color> get _colors => [
    StillsetColors.work,
    StillsetColors.workLight,
    StillsetColors.workDeep,
    StillsetColors.rest,
    StillsetColors.restLight,
    StillsetColors.textPrimary,
  ];

  static List<_Piece> burst(int count, Random r) => [
    for (var i = 0; i < count; i++)
      _Piece(
        0.15 + r.nextDouble() * 0.75,
        1.2 + pow(r.nextDouble(), 0.7) * 1.8,
        (r.nextDouble() - 0.5) * 14,
        r.nextDouble() * pi,
        _colors[r.nextInt(_colors.length)].withValues(alpha: 0.75 + r.nextDouble() * 0.25),
        r.nextBool(),
        r.nextDouble() * 0.08,
      ),
  ];
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.progress);

  final List<_Piece> pieces;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(-10, size.height + 10);
    final h = size.height;
    for (final p in pieces) {
      final t = ((progress - p.delay) / (1 - p.delay)).clamp(0.0, 1.0) * 2.6; // seconds
      if (t <= 0) continue;
      // Fast out of the popper, slowed by air, then drifting down.
      final travel = p.speed * h * (1 - exp(-3 * t)) / 3;
      final fall = 0.05 * h * t * t;
      final pos = origin + Offset(sin(p.angle) * travel + 10 * t, -cos(p.angle) * travel + fall);
      final fade = progress < 0.7 ? 1.0 : (1 - (progress - 0.7) / 0.3);
      final paint = Paint()..color = p.color.withValues(alpha: p.color.a * fade);
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.turn + p.spin * t);
      if (p.square) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(-5, -2.5, 10, 5), const Radius.circular(1.5)),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, 3, paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.progress != progress;
}
