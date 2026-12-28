import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// The app's tabs, in a capsule at the top of the screen.
class HomeTabs extends StatelessWidget {
  const HomeTabs({super.key, required this.labels, required this.selected, required this.onSelected});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  static const height = 48.0;

  /// Over them.
  static const top = 12.0;

  @override
  // Past a point larger words would not fit, and each would shrink by itself.
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.2,
        child: _capsule(),
      );

  Widget _capsule() => Container(
        height: height,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: StillsetColors.border),
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: Row(
          children: [
            for (final (i, label) in labels.indexed)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == selected,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(height / 2),
                    onTap: () => onSelected(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: i == selected ? StillsetColors.work.withValues(alpha: .17) : Colors.transparent,
                        borderRadius: BorderRadius.circular(height / 2),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: StillsetFonts.weight(
                            TextStyle(
                              fontSize: 14,
                              color: i == selected ? StillsetColors.work : StillsetColors.textSecondary,
                            ),
                            FontWeight.w600,
                          ),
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
