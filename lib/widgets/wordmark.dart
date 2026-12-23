import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// The name as a logo, as on the site: the ring, then "Still" in white and
/// "set" in lime. Only where the name stands for the app; inside a sentence
/// it is plain text.
class StillsetWordmark extends StatelessWidget {
  const StillsetWordmark({super.key, this.size = 28, this.ring = true});

  /// The height of the letters.
  final double size;

  /// Whether the ring stands before the name.
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final style = StillsetFonts.heading(size).copyWith(letterSpacing: -0.03 * size);
    return Semantics(
      label: 'Stillset',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ring) ...[
            SizedBox.square(dimension: size * 0.95, child: const CustomPaint(painter: _RingPainter())),
            SizedBox(width: size * 0.32),
          ],
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Still'),
                TextSpan(text: 'set', style: style.copyWith(color: StillsetColors.work)),
              ],
            ),
            style: style,
          ),
        ],
      ),
    );
  }
}

/// The app icon's ring: a dark track and a lime gradient arc open at the top.
class _RingPainter extends CustomPainter {
  const _RingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // As in the icon: stroke 44 on a radius of 150, gap of 60° just left of
    // the top, gradient corner to corner.
    final stroke = size.width * 44 / 344;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawCircle(
      rect.center,
      rect.width / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = StillsetColors.surfaceRaised,
    );
    canvas.drawArc(
      rect,
      -70 * math.pi / 180,
      300 * math.pi / 180,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..shader = StillsetGradients.work.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) => false;
}
