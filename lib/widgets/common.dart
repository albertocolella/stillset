import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'format.dart';
import 'step_button.dart';
import 'whole_words.dart';

/// The pill-shaped primary action ("Inizia", "Fatto"). Its gradient is
/// barely there: the bright ones are for progress (ring, bars) and the logo.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.height = 60,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.4,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: StillsetGradients.button,
            borderRadius: BorderRadius.circular(height / 2),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(height / 2),
              onTap: onPressed,
              child: SizedBox(
                height: height,
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: StillsetFonts.weight(
                          TextStyle(fontSize: 18, color: StillsetColors.background),
                          FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Two or more mutually exclusive options in a rounded track
/// ("Uomo / Donna", "kg · cm / lb · ft").
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final Map<T, String> options;

  /// Null while nothing is chosen yet.
  final T? selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: StillsetColors.surface,
        border: Border.all(color: StillsetColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final entry in options.entries)
            Expanded(
              child: Semantics(
                selected: entry.key == selected,
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(entry.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: entry.key == selected
                          ? StillsetColors.textPrimary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: WholeWords(
                      entry.value,
                      textAlign: TextAlign.center,
                      style: StillsetFonts.weight(
                        TextStyle(
                          fontSize: 15,
                          color: entry.key == selected
                              ? StillsetColors.background
                              : StillsetColors.textSoft,
                        ),
                        FontWeight.w600,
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

/// Uppercase section label.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: StillsetFonts.label());
}

/// What the "i" beside a setting opens: a few words on what it is.
void showInfo(BuildContext context, {required String title, required String text}) => unawaited(showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        scrollable: true,
        content: Text(text),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.ok))],
      ),
    ));

/// "− value +" control for reps, seconds, kilos and rests.
class ValueStepper extends StatelessWidget {
  const ValueStepper({
    super.key,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.width = 64,
    this.semanticLabel,
    this.unit,
    this.onHeld,
    this.onType,
  });

  final String value;

  /// Small, after the value: "kg".
  final String? unit;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  /// One step, −1 or 1, while − or + is held down; without it, a tap's step.
  final void Function(int direction, bool large)? onHeld;

  /// A tap on the value, to write it.
  final VoidCallback? onType;
  final double width;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StepButton(
          icon: Icons.remove_rounded,
          onStep: onMinus,
          onHeld: onHeld == null ? null : (large) => onHeld!(-1, large),
          tooltip: context.l10n.less,
          disabledColor: StillsetColors.surface,
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onType,
          child: SizedBox(
            width: width,
            // As tall as − and +, to be easy to hit.
            height: onType == null ? null : 40,
            // A long value, like 102.5, shrinks instead of breaking onto two lines.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text.rich(
                ValueUnit.span(value, unit),
                maxLines: 1,
                semanticsLabel: semanticLabel == null ? null : [semanticLabel, value, ?unit].join(' '),
                style: StillsetFonts.heading(20),
              ),
            ),
          ),
        ),
        StepButton(
          icon: Icons.add_rounded,
          onStep: onPlus,
          onHeld: onHeld == null ? null : (large) => onHeld!(1, large),
          tooltip: context.l10n.more,
          disabledColor: StillsetColors.surface,
        ),
      ],
    );
  }
}

/// A value with its unit, smaller, beside it.
abstract final class ValueUnit {
  static TextSpan span(String value, String? unit) => TextSpan(text: value, children: [
        if (unit != null)
          TextSpan(text: ' $unit', style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
      ]);
}

/// A rounded dark card used for list rows and blocks.
class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, required this.child, this.onTap, this.padding, this.borderColor});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: StillsetColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor ?? StillsetColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding ?? const EdgeInsets.all(16), child: child),
      ),
    );
  }
}

/// The primary button pinned at the bottom of a screen, above the system bar.
class BottomAction extends StatelessWidget {
  const BottomAction({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 16), child: child),
    );
  }
}

/// The tinted strip behind a swiped card: the work colour to duplicate, red to delete.
class SwipeBackground extends StatelessWidget {
  const SwipeBackground({super.key, required this.alignment, required this.color, required this.icon, required this.label});

  final Alignment alignment;
  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final left = alignment == Alignment.centerLeft;
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        border: Border.all(color: color.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      alignment: alignment,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!left) Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          if (!left) const SizedBox(width: 8),
          Icon(icon, color: color),
          if (left) const SizedBox(width: 8),
          if (left) Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
