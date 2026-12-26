import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../pro/pro_screen.dart';
import '../theme/color_set.dart';
import '../theme/stillset_theme.dart';
import 'common.dart';
import 'format.dart';

/// "Colore" in Profilo, with Pro: shows the set in use, and tapping it opens
/// the sets.
class ColorSetRow extends StatelessWidget {
  const ColorSetRow({super.key, required this.selected, required this.onChanged, this.locked = false});

  final ColorSet selected;

  /// Until Pro is bought, a tap shows what it offers.
  final bool locked;
  final ValueChanged<ColorSet> onChanged;

  static String nameOf(ColorSet set, AppLocalizations l) => switch (set) {
        ColorSet.lime => l.colorLime,
        ColorSet.pink => l.colorPink,
        ColorSet.orange => l.colorOrange,
        ColorSet.violet => l.colorViolet,
        ColorSet.blue => l.colorBlue,
        ColorSet.mint => l.colorMint,
      };

  Future<void> _choose(BuildContext context) async {
    if (locked) {
      await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProScreen()));
      return;
    }
    final chosen = await showModalBottomSheet<ColorSet>(
      context: context,
      backgroundColor: StillsetColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ColorSetSheet(selected: selected),
    );
    if (chosen != null && chosen != selected) onChanged(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SurfaceCard(
      padding: const EdgeInsets.all(12),
      onTap: () => _choose(context),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: StillsetColors.surfaceRaised),
            child: const Icon(Icons.palette_outlined, size: 20, color: StillsetColors.textPrimary),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(l.color, style: const TextStyle(fontSize: 16))),
          if (locked)
            const ProBadge()
          else ...[
            _Dot(color: selected.work[1], size: 14),
            const SizedBox(width: 8),
            Text(nameOf(selected, l), style: const TextStyle(fontSize: 15, color: StillsetColors.textSecondary)),
          ],
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
        ],
      ),
    );
  }
}

class _ColorSetSheet extends StatelessWidget {
  const _ColorSetSheet({required this.selected});

  final ColorSet selected;

  static const _perRow = 3;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.color, style: StillsetFonts.heading(20)),
            const SizedBox(height: 6),
            Text(l.colorHint, style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
            const SizedBox(height: 8),
            for (var i = 0; i < ColorSet.values.length; i += _perRow)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  spacing: 10,
                  children: [
                    for (final set in ColorSet.values.skip(i).take(_perRow))
                      Expanded(child: _ColorSetTile(set: set, selected: set == selected)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A set as a ring in its work colours around a dot in its rest colour.
class _ColorSetTile extends StatelessWidget {
  const _ColorSetTile({required this.set, required this.selected});

  final ColorSet set;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = set.work[1];
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: StillsetColors.background,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(width: selected ? 2 : 1, color: selected ? color : StillsetColors.border),
        ),
        child: InkWell(
          key: Key('colors.${set.name}'),
          onTap: () => Navigator.pop(context, set),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
            child: Column(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: StillsetGradients.of(set.work)),
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: StillsetColors.background),
                    child: _Dot(color: set.rest[1], size: 22),
                  ),
                ),
                const SizedBox(height: 12),
                // As tall in every tile, also where a long name shrinks.
                SizedBox(
                  height: MediaQuery.textScalerOf(context).scale(20),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      children: [
                        if (selected) ...[
                          Icon(Icons.check_rounded, size: 16, color: color),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          ColorSetRow.nameOf(set, context.l10n),
                          style: TextStyle(fontSize: 14, fontWeight: selected ? FontWeight.w600 : null),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(shape: BoxShape.circle, color: color));
}
