import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/wordmark.dart';

/// First launch: name, sex (for exercise images and calories), units, height
/// and weight. Everything can be changed later from the profile.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final ValueChanged<Profile> onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  Sex _sex = Sex.male;
  UnitSystem _units = UnitSystem.metric;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _height, _weight]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  double? _parse(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  /// The profile typed so far, in metric, or null while something is missing.
  Profile? get _profile {
    final name = _name.text.trim();
    final height = _parse(_height);
    final weight = _parse(_weight);
    if (name.isEmpty || height == null || weight == null || height <= 0 || weight <= 0) {
      return null;
    }
    final metric = _units == UnitSystem.metric;
    return Profile(
      name: name,
      sex: _sex,
      units: _units,
      heightCm: metric ? height : Units.inchToCm(height),
      weightKg: metric ? weight : Units.lbToKg(weight),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final metric = _units == UnitSystem.metric;
    final profile = _profile;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                children: [
                  const Align(alignment: Alignment.centerLeft, child: StillsetWordmark(size: 22)),
                  const SizedBox(height: 28),
                  Text(l.onboardingTitle, style: StillsetFonts.heading(32)),
                  const SizedBox(height: 8),
                  Text(
                    l.onboardingBody,
                    style: const TextStyle(fontSize: 14, height: 1.5, color: StillsetColors.textSecondary),
                  ),
                  const SizedBox(height: 26),
                  SectionLabel(l.name),
                  const SizedBox(height: 8),
                  TextField(
                    key: const Key('onboarding.name'),
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(fontSize: 17),
                  ),
                  const SizedBox(height: 18),
                  SectionLabel(l.gender),
                  const SizedBox(height: 8),
                  SegmentedChoice<Sex>(
                    options: {Sex.male: l.male, Sex.female: l.female},
                    selected: _sex,
                    onChanged: (v) => setState(() => _sex = v),
                  ),
                  const SizedBox(height: 8),
                  // The third choice is too long to share the row.
                  SegmentedChoice<Sex>(
                    key: const Key('onboarding.nonBinary'),
                    options: {Sex.nonBinary: l.nonBinary},
                    selected: _sex,
                    onChanged: (v) => setState(() => _sex = v),
                  ),
                  const SizedBox(height: 18),
                  SectionLabel(l.units),
                  const SizedBox(height: 8),
                  SegmentedChoice<UnitSystem>(
                    options: {UnitSystem.metric: l.unitsMetric, UnitSystem.imperial: l.unitsImperial},
                    selected: _units,
                    onChanged: (v) => setState(() => _units = v),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _NumberField(
                          fieldKey: const Key('onboarding.height'),
                          label: l.height,
                          suffix: metric ? 'cm' : 'in',
                          controller: _height,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _NumberField(
                          fieldKey: const Key('onboarding.weight'),
                          label: l.weight,
                          suffix: metric ? 'kg' : 'lb',
                          controller: _weight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: GradientButton(
                label: l.start,
                onPressed: profile == null ? null : () => widget.onDone(profile),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.fieldKey,
    required this.label,
    required this.suffix,
    required this.controller,
  });

  final Key fieldKey;
  final String label;
  final String suffix;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label),
        const SizedBox(height: 8),
        TextField(
          key: fieldKey,
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          style: StillsetFonts.heading(22),
          decoration: InputDecoration(
            suffixText: suffix,
            suffixStyle: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
          ),
        ),
      ],
    );
  }
}
