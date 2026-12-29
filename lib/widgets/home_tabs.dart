import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// The app's tabs, in a capsule at the bottom of the screen.
class HomeTabs extends StatelessWidget {
  const HomeTabs({super.key, required this.labels, required this.selected, required this.onSelected});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  static const height = 48.0;

  /// Around the capsule, at the bottom of the screen.
  static const margin = EdgeInsets.fromLTRB(20, 8, 20, 12);

  /// What the tabs take from the bottom of the screen, over the phone's bar.
  static const space = height + 8 + 12;
  static const _size = 14.0;

  /// Over the head of a [RingPage], as tall as they are.
  static const top = 12.0;

  @override
  // Past a point larger words would not fit, and each would shrink by itself.
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: LayoutBuilder(builder: _capsule),
      );

  static const _padding = 8.0;

  TextStyle _style(BuildContext context, double size, Color color) => StillsetFonts.weight(
        DefaultTextStyle.of(context).style.copyWith(fontSize: size, color: color),
        FontWeight.w600,
      );

  /// Each tab is as wide as its word asks, and all the words shrink alike
  /// when they are too many for the screen.
  Widget _capsule(BuildContext context, BoxConstraints box) {
    const inset = 4.0;
    final widths = [
      for (final label in labels)
        TextPainter.computeWidth(
          text: TextSpan(text: label, style: _style(context, _size, StillsetColors.work)),
          textDirection: TextDirection.ltr,
          textScaler: MediaQuery.textScalerOf(context),
        ),
    ];
    final words = widths.fold(0.0, (a, b) => a + b);
    final room = box.maxWidth - 2 * (inset + 1) - labels.length * 2 * _padding;
    // A little less than what fits, for the rounding of the letters.
    final size = _size * math.min(1, room * .98 / words);
    final spare = math.max(0.0, room - words) / labels.length;
    return Container(
        height: height,
        padding: const EdgeInsets.all(inset),
        decoration: BoxDecoration(
          border: Border.all(color: StillsetColors.border),
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: Row(
          children: [
            for (final (i, label) in labels.indexed)
              Expanded(
                flex: ((widths[i] * size / _size + 2 * _padding + spare) * 100).round(),
                child: Semantics(
                  button: true,
                  selected: i == selected,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(height / 2),
                    onTap: () => onSelected(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: _padding),
                      decoration: BoxDecoration(
                        color: i == selected ? StillsetColors.work.withValues(alpha: .17) : Colors.transparent,
                        borderRadius: BorderRadius.circular(height / 2),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: _style(context, size, i == selected ? StillsetColors.work : StillsetColors.textSecondary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
  }
}
