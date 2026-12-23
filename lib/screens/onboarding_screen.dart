import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/format.dart';
import '../widgets/wordmark.dart';

/// The questions, in the order their halos light up, then "Inizia".
enum _Step { name, gender, units, height, weight, start }

/// First launch: name, sex (for exercise images and calories), units, height
/// and weight. Everything can be changed later from the profile. A pulsing
/// halo, like the first-run guide's, shows what to fill in next.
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

  /// Gender and units start with a choice already made: their halo goes on
  /// a tap, even on that same choice.
  bool _sexTapped = false;
  bool _unitsTapped = false;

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

  bool _filled(TextEditingController c) => (_parse(c) ?? 0) > 0;

  /// The first question still open. Answering a later one also closes the
  /// two that can be left as they are, gender and units.
  _Step get _step {
    final measured = _filled(_height) || _filled(_weight);
    if (_name.text.trim().isEmpty) return _Step.name;
    if (!_sexTapped && !_unitsTapped && !measured) return _Step.gender;
    if (!_unitsTapped && !measured) return _Step.units;
    if (!_filled(_height)) return _Step.height;
    if (!_filled(_weight)) return _Step.weight;
    return _Step.start;
  }

  void _pickSex(Sex sex) => setState(() {
        _sex = sex;
        _sexTapped = true;
      });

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
    final step = _step;
    Widget halo(_Step s, Widget child, {double radius = 16}) => PulsingHalo(
          lit: step == s,
          radius: radius,
          haloKey: Key('onboarding.halo.${s.name}'),
          child: child,
        );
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
                  halo(
                    _Step.name,
                    TextField(
                      key: const Key('onboarding.name'),
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(fontSize: 17),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionLabel(l.gender),
                  const SizedBox(height: 8),
                  halo(
                    _Step.gender,
                    Column(
                      children: [
                        SegmentedChoice<Sex>(
                          options: {Sex.male: l.male, Sex.female: l.female},
                          selected: _sex,
                          onChanged: _pickSex,
                        ),
                        const SizedBox(height: 8),
                        // The third choice is too long to share the row.
                        SegmentedChoice<Sex>(
                          key: const Key('onboarding.nonBinary'),
                          options: {Sex.nonBinary: l.nonBinary},
                          selected: _sex,
                          onChanged: _pickSex,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  SectionLabel(l.units),
                  const SizedBox(height: 8),
                  halo(
                    _Step.units,
                    SegmentedChoice<UnitSystem>(
                      options: {UnitSystem.metric: l.unitsMetric, UnitSystem.imperial: l.unitsImperial},
                      selected: _units,
                      onChanged: (v) => setState(() {
                        _units = v;
                        _unitsTapped = true;
                      }),
                    ),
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
                          halo: (field) => halo(_Step.height, field),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _NumberField(
                          fieldKey: const Key('onboarding.weight'),
                          label: l.weight,
                          suffix: metric ? 'kg' : 'lb',
                          controller: _weight,
                          halo: (field) => halo(_Step.weight, field),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: halo(
                _Step.start,
                GradientButton(
                  label: l.start,
                  onPressed: profile == null ? null : () => widget.onDone(profile),
                ),
                radius: 30,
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
    required this.halo,
  });

  final Key fieldKey;
  final String label;
  final String suffix;
  final TextEditingController controller;

  /// Puts the halo around the field alone, not its label.
  final Widget Function(Widget field) halo;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label),
        const SizedBox(height: 8),
        halo(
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
        ),
      ],
    );
  }
}
