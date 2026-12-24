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

class _OnboardingScreenState extends State<OnboardingScreen> with WidgetsBindingObserver {
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _nameFocus = FocusNode();
  final _heightFocus = FocusNode();
  final _weightFocus = FocusNode();
  bool _keyboardUp = false;

  /// Nothing is chosen for the person: both wait for a tap.
  Sex? _sex;
  UnitSystem? _units;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    for (final Listenable c in [_name, _height, _weight, _nameFocus, _heightFocus, _weightFocus]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void didChangeMetrics() {
    // Android's back button hides the keyboard but leaves the field focused:
    // hiding it means the answer is done.
    final up = View.of(context).viewInsets.bottom > 0;
    if (_keyboardUp && !up) _stopTyping();
    _keyboardUp = up;
  }

  void _stopTyping() {
    for (final f in [_nameFocus, _heightFocus, _weightFocus]) {
      f.unfocus();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _nameFocus.dispose();
    _heightFocus.dispose();
    _weightFocus.dispose();
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  double? _parse(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  bool _filled(TextEditingController c) => (_parse(c) ?? 0) > 0;

  /// The first question still open. Null while typing an answer: the field
  /// being typed in is already outlined in lime, and a halo elsewhere would
  /// make two.
  _Step? get _step {
    if (_nameFocus.hasFocus) return _name.text.trim().isEmpty ? _Step.name : null;
    if (_heightFocus.hasFocus) return _filled(_height) ? null : _Step.height;
    if (_weightFocus.hasFocus) return _filled(_weight) ? null : _Step.weight;
    if (_name.text.trim().isEmpty) return _Step.name;
    if (_sex == null) return _Step.gender;
    if (_units == null) return _Step.units;
    if (!_filled(_height)) return _Step.height;
    if (!_filled(_weight)) return _Step.weight;
    return _Step.start;
  }

  void _pickSex(Sex sex) {
    _stopTyping();
    setState(() => _sex = sex);
  }

  void _pickUnits(UnitSystem units) {
    _stopTyping();
    setState(() => _units = units);
  }

  /// The profile typed so far, in metric, or null while something is missing.
  Profile? get _profile {
    final name = _name.text.trim();
    final sex = _sex;
    final units = _units;
    final height = _parse(_height);
    final weight = _parse(_weight);
    if (name.isEmpty || sex == null || units == null) return null;
    if (height == null || weight == null || height <= 0 || weight <= 0) return null;
    final metric = units == UnitSystem.metric;
    return Profile(
      name: name,
      sex: sex,
      units: units,
      heightCm: metric ? height : Units.inchToCm(height),
      weightKg: metric ? weight : Units.lbToKg(weight),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final units = _units;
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
                      focusNode: _nameFocus,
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
                      onChanged: _pickUnits,
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _NumberField(
                          fieldKey: const Key('onboarding.height'),
                          label: l.height,
                          suffix: switch (units) { null => null, UnitSystem.metric => 'cm', UnitSystem.imperial => 'in' },
                          controller: _height,
                          focusNode: _heightFocus,
                          // On to the weight, with the keyboard still open.
                          action: TextInputAction.next,
                          halo: (field) => halo(_Step.height, field),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _NumberField(
                          fieldKey: const Key('onboarding.weight'),
                          label: l.weight,
                          suffix: switch (units) { null => null, UnitSystem.metric => 'kg', UnitSystem.imperial => 'lb' },
                          controller: _weight,
                          focusNode: _weightFocus,
                          action: TextInputAction.done,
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
    required this.focusNode,
    required this.action,
    required this.halo,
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
