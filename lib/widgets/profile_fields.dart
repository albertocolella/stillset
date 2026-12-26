import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import 'common.dart';
import 'format.dart';

/// The person's answers, asked on first launch and changed in Profilo.

class GenderField extends StatelessWidget {
  const GenderField({super.key, required this.selected, required this.onChanged});

  /// Null while nothing is chosen yet.
  final Sex? selected;
  final ValueChanged<Sex> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        SegmentedChoice<Sex>(
          options: {Sex.male: l.male, Sex.female: l.female},
          selected: selected,
          onChanged: onChanged,
        ),
        const SizedBox(height: 8),
        // The third choice is too long to share the row.
        SegmentedChoice<Sex>(
          options: {Sex.nonBinary: l.nonBinary},
          selected: selected,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// The year of birth. A tap opens a wheel.
class BirthYearField extends StatelessWidget {
  const BirthYearField({super.key, required this.value, required this.onChanged, this.onOpen});

  final BirthDate? value;

  /// A day and month already given are kept.
  final ValueChanged<BirthDate> onChanged;

  /// Called before the wheel opens, to close the keyboard.
  final VoidCallback? onOpen;

  Future<void> _pick(BuildContext context) async {
    onOpen?.call();
    final last = DateTime.now().year - 1;
    final first = last - 109;
    var year = (value?.year ?? last - 29).clamp(first, last);
    final picked = await _pickOnWheels<int>(
      context,
      title: context.l10n.birthYear,
      wheels: (_) => [
        _Wheel(
          key: const Key('birthYear.wheel'),
          first: year - first,
          labels: [for (var y = first; y <= last; y++) '$y'],
          onChanged: (i) => year = first + i,
        ),
      ],
      result: () => year,
    );
    if (picked != null) onChanged(value?.inYear(picked) ?? BirthDate(picked));
  }

  @override
  Widget build(BuildContext context) => _PickField(
        text: value == null ? null : '${value!.year}',
        hint: context.l10n.birthYearHint,
        onTap: () => _pick(context),
      );
}

/// The day and month of birth, never needed. A tap opens two wheels, in the
/// order of the app's language. They wait for the year.
class BirthDayField extends StatelessWidget {
  const BirthDayField({super.key, required this.value, required this.onChanged, this.onOpen});

  final BirthDate? value;
  final ValueChanged<BirthDate> onChanged;

  /// Called before the wheels open, to close the keyboard.
  final VoidCallback? onOpen;

  Future<void> _pick(BuildContext context, int year) async {
    onOpen?.call();
    final fmt = Fmt.of(context);
    var month = value?.month ?? 1;
    var day = value?.day ?? 1;
    final picked = await _pickOnWheels<BirthDate>(
      context,
      title: context.l10n.birthDay,
      wheels: (rebuild) {
        final days = _Wheel(
          key: const Key('birthDay.day'),
          first: day - 1,
          labels: [for (var d = 1; d <= BirthDate.daysIn(year, month); d++) '$d'],
          onChanged: (i) => day = i + 1,
        );
        final months = _Wheel(
          key: const Key('birthDay.month'),
          first: month - 1,
          labels: [for (var m = 1; m <= 12; m++) fmt.month(m)],
          onChanged: (i) => rebuild(() => month = i + 1),
        );
        return fmt.dayFirst ? [days, months] : [months, days];
      },
      // The wheel of a longer month may still stand past the end of this one.
      result: () => BirthDate.full(year, month, math.min(day, BirthDate.daysIn(year, month))),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final born = value;
    return _PickField(
      text: switch (born) {
        BirthDate(:final year, :final month?, :final day?) => Fmt.of(context).dayMonth(DateTime(year, month, day)),
        _ => null,
      },
      hint: context.l10n.birthDayHint,
      onTap: born == null ? null : () => _pick(context, born.year),
    );
  }
}

/// A sheet with one or more wheels and "Fatto". Null when it was closed
/// without that.
Future<T?> _pickOnWheels<T>(
  BuildContext context, {
  required String title,
  required List<Widget> Function(StateSetter rebuild) wheels,
  required T Function() result,
}) =>
    showModalBottomSheet<T>(
      context: context,
      backgroundColor: StillsetColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: StillsetFonts.heading(20)),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: StatefulBuilder(
                  builder: (_, rebuild) => Row(children: [for (final w in wheels(rebuild)) Expanded(child: w)]),
                ),
              ),
              const SizedBox(height: 16),
              GradientButton(
                key: const Key('birth.done'),
                label: context.l10n.done,
                onPressed: () => Navigator.of(context).pop(result()),
              ),
            ],
          ),
        ),
      ),
    );

class _Wheel extends StatefulWidget {
  const _Wheel({super.key, required this.first, required this.labels, required this.onChanged});

  /// Where the wheel stands when it opens.
  final int first;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final _controller = FixedExtentScrollController(initialItem: widget.first);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CupertinoTheme(
        data: const CupertinoThemeData(brightness: Brightness.dark),
        child: CupertinoPicker(
          scrollController: _controller,
          itemExtent: MediaQuery.textScalerOf(context).scale(20) + 18,
          onSelectedItemChanged: widget.onChanged,
          children: [
            for (final label in widget.labels)
              Center(
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(fontFamily: 'Inter', fontSize: 20, color: StillsetColors.textPrimary),
                ),
              ),
          ],
        ),
      );
}

/// Looks like the text fields around it, but opens something to choose from.
class _PickField extends StatelessWidget {
  const _PickField({required this.text, required this.hint, required this.onTap});

  /// The answer, or null for the [hint].
  final String? text;
  final String hint;

  /// Null while it has to wait for another answer.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: onTap != null,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Material(
            color: StillsetColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: StillsetColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Keeps the height of a full line when the text shrinks.
                    const Text('', style: TextStyle(fontSize: 17)),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          text ?? hint,
                          style: TextStyle(
                            fontSize: 17,
                            color: text == null ? StillsetColors.textTertiary : StillsetColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                    const Icon(Icons.expand_more_rounded, size: 20, color: StillsetColors.textSecondary),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.fieldKey,
    required this.label,
    required this.suffix,
    required this.controller,
    required this.focusNode,
    required this.action,
    this.halo = _plain,
  });

  final Key fieldKey;
  final String label;

  /// The unit, or null while it isn't chosen: a number would mean nothing
  /// yet, so the field waits.
  final String? suffix;
  final TextEditingController controller;
  final FocusNode focusNode;
  final TextInputAction action;

  /// Puts the halo around the field alone, not its label.
  final Widget Function(Widget field) halo;

  static Widget _plain(Widget field) => field;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label),
        const SizedBox(height: 8),
        halo(
          Opacity(
            opacity: suffix == null ? 0.4 : 1,
            child: TextField(
              key: fieldKey,
              enabled: suffix != null,
              controller: controller,
              focusNode: focusNode,
              textInputAction: action,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
              style: StillsetFonts.heading(22),
              decoration: InputDecoration(
                suffixText: suffix,
                suffixStyle: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
