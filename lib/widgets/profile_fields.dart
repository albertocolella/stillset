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

/// The day of birth, looking like the text fields around it. A tap opens
/// three wheels, in the order of the app's language.
class BirthDateField extends StatelessWidget {
  const BirthDateField({super.key, required this.value, required this.onChanged, this.onOpen});

  final DateTime? value;
  final ValueChanged<DateTime> onChanged;

  /// Called before the wheels open, to close the keyboard.
  final VoidCallback? onOpen;

  Future<void> _pick(BuildContext context) async {
    onOpen?.call();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    var day = value ?? DateTime(today.year - 30);
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      backgroundColor: StillsetColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.birthDate, style: StillsetFonts.heading(20)),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: CupertinoTheme(
                  data: const CupertinoThemeData(
                    brightness: Brightness.dark,
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle:
                          TextStyle(fontFamily: 'Inter', fontSize: 20, color: StillsetColors.textPrimary),
                    ),
                  ),
                  child: CupertinoDatePicker(
                    key: const Key('birthDate.wheels'),
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: day,
                    minimumDate: DateTime(today.year - 110),
                    minimumYear: today.year - 110,
                    maximumDate: today,
                    maximumYear: today.year,
                    onDateTimeChanged: (d) => day = DateTime(d.year, d.month, d.day),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GradientButton(
                key: const Key('birthDate.done'),
                label: context.l10n.done,
                onPressed: () => Navigator.of(context).pop(day),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final day = value;
    return Semantics(
      button: true,
      child: Material(
        color: StillsetColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: StillsetColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _pick(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    day == null ? context.l10n.birthDateHint : Fmt.of(context).fullDate(day),
                    style: TextStyle(
                      fontSize: 17,
                      color: day == null ? StillsetColors.textTertiary : StillsetColors.textPrimary,
                    ),
                  ),
                ),
                const Icon(Icons.calendar_today_rounded, size: 18, color: StillsetColors.textSecondary),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
