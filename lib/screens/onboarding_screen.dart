import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/guide_veil.dart';
import '../widgets/format.dart';
import '../widgets/profile_fields.dart';
import '../widgets/wordmark.dart';

/// The questions, in the order their halos light up, then "Inizia".
enum _Step { gender, birthDate, units, height, weight, start }

/// First launch: gender, date of birth, units, height and weight.
/// All are needed to go on, and can be changed later from the profile, where
/// a name can be added too. While
/// [guided], a pulsing halo, like the first-run guide's, shows what to fill
/// in next.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.guided = true, required this.onDone});

  /// False for someone who has skipped the tutorial: no shade and no halo.
  final bool guided;

  final ValueChanged<Profile> onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with WidgetsBindingObserver, UnfocusWithKeyboard {
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _heightFocus = FocusNode();
  final _weightFocus = FocusNode();

  /// Nothing is chosen for the person: these wait for a tap.
  Sex? _sex;
  DateTime? _birthDate;
  UnitSystem? _units;

  @override
  void initState() {
    super.initState();
    for (final Listenable c in [_height, _weight, _heightFocus, _weightFocus]) {
      c.addListener(() => setState(() {}));
    }
  }

  final _scroll = ScrollController();
  final _stepKeys = {for (final s in _Step.values) s: GlobalKey()};
  _Step? _shown = _Step.gender;

  /// Brings the question that has just lit up into view, if it isn't.
  void _follow(_Step? step) {
    if (step == null || step == _shown) return;
    _shown = step;
    if (step == _Step.start) return; // Always on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final box = _stepKeys[step]!.currentContext?.findRenderObject();
      if (!mounted || box == null || !_scroll.hasClients) return;
      final viewport = RenderAbstractViewport.of(box);
      final position = _scroll.position;
      // Room for the halo below, and for the label above.
      final lowest = viewport.getOffsetToReveal(box, 1).offset + 20;
      final highest = viewport.getOffsetToReveal(box, 0).offset - 44;
      final to = (position.pixels < lowest ? lowest : position.pixels > highest ? highest : position.pixels)
          .clamp(position.minScrollExtent, position.maxScrollExtent);
      if (to == position.pixels) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(to);
      } else {
        _scroll.animateTo(to, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  List<FocusNode> get typingFields => [_heightFocus, _weightFocus];

  @override
  void dispose() {
    _scroll.dispose();
    _heightFocus.dispose();
    _weightFocus.dispose();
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
    if (_heightFocus.hasFocus) return _filled(_height) ? null : _Step.height;
    if (_weightFocus.hasFocus) return _filled(_weight) ? null : _Step.weight;
    if (_sex == null) return _Step.gender;
    if (_birthDate == null) return _Step.birthDate;
    if (_units == null) return _Step.units;
    if (!_filled(_height)) return _Step.height;
    if (!_filled(_weight)) return _Step.weight;
    return _Step.start;
  }

  void _pickSex(Sex sex) {
    stopTyping();
    setState(() => _sex = sex);
  }

  void _pickUnits(UnitSystem units) {
    stopTyping();
    setState(() => _units = units);
  }

  bool get _complete =>
      _sex != null &&
      _birthDate != null &&
      _units != null &&
      _filled(_height) &&
      _filled(_weight);

  /// The answers, in metric, once they are [_complete].
  Profile get _profile {
    final metric = _units == UnitSystem.metric;
    final height = _parse(_height)!;
    final weight = _parse(_weight)!;
    return Profile(
      name: '',
      sex: _sex,
      birthDate: _birthDate,
      units: _units!,
      heightCm: metric ? height : Units.inchToCm(height),
      weightKg: metric ? weight : Units.lbToKg(weight),
    );
  }

  @override
  Widget build(BuildContext context) => GuideVeil(
        active: widget.guided,
        // Lighter than in the guide: these are questions of one form.
        shade: 0.45,
        child: _screen(context),
      );

  Widget _screen(BuildContext context) {
    final l = context.l10n;
    final units = _units;
    final step = widget.guided ? _step : null;
    _follow(step);
    Widget halo(_Step s, Widget child, {double radius = 16}) => PulsingHalo(
          key: _stepKeys[s],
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
              // Not a lazy list: the next question can be below the fold.
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Only the questions to come are in the shade: an answer
                    // that went dark would look lost.
                    GuideSpot(on: true, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    const Align(alignment: Alignment.centerLeft, child: StillsetWordmark(size: 22)),
                    const SizedBox(height: 28),
                    Text(l.onboardingTitle, style: StillsetFonts.heading(32)),
                    const SizedBox(height: 8),
                    Text(
                      l.onboardingBody,
                      style: const TextStyle(fontSize: 14, height: 1.5, color: StillsetColors.textSecondary),
                    ),
                    ])),
                    const SizedBox(height: 26),
                    GuideSpot(on: _sex != null, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SectionLabel(l.gender),
                    const SizedBox(height: 8),
                    halo(
                      _Step.gender,
                      GenderField(selected: _sex, onChanged: _pickSex),
                    ),
                    ])),
                    const SizedBox(height: 18),
                    GuideSpot(on: _birthDate != null, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SectionLabel(l.birthDate),
                    const SizedBox(height: 8),
                    halo(
                      _Step.birthDate,
                      BirthDateField(
                        key: const Key('onboarding.birthDate'),
                        value: _birthDate,
                        onOpen: stopTyping,
                        onChanged: (d) => setState(() => _birthDate = d),
                      ),
                    ),
                    ])),
                    const SizedBox(height: 18),
                    GuideSpot(on: units != null, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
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
                    ])),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: GuideSpot(on: _filled(_height), child: NumberField(
                            fieldKey: const Key('onboarding.height'),
                            label: l.height,
                            suffix: switch (units) { null => null, UnitSystem.metric => 'cm', UnitSystem.imperial => 'in' },
                            controller: _height,
                            focusNode: _heightFocus,
                            // On to the weight, with the keyboard still open.
                            action: TextInputAction.next,
                            halo: (field) => halo(_Step.height, field),
                          )),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GuideSpot(on: _filled(_weight), child: NumberField(
                            fieldKey: const Key('onboarding.weight'),
                            label: l.weight,
                            suffix: switch (units) { null => null, UnitSystem.metric => 'kg', UnitSystem.imperial => 'lb' },
                            controller: _weight,
                            focusNode: _weightFocus,
                            action: TextInputAction.done,
                            halo: (field) => halo(_Step.weight, field),
                          )),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: halo(
                _Step.start,
                GradientButton(
                  label: l.start,
                  onPressed: _complete ? () => widget.onDone(_profile) : null,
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
