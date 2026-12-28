import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'launch_ring.dart';

/// The name as a logo, as on the site: the ring, then "Still" in white and
/// "set" in the work colour. Only where the name stands for the app; inside a sentence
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
            SizedBox.square(dimension: size * 0.95, child: CustomPaint(painter: IconRingPainter(progress: 1, gradient: StillsetGradients.work))),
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
