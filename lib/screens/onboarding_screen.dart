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
enum _Step { name, gender, birthDate, units, height, weight, start }

/// First launch: name, gender, date of birth, units, height and weight.
/// Everything can be skipped, and changed later from the profile. A pulsing halo, like the
/// first-run guide's, shows what to fill in next.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  final ValueChanged<Profile> onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> with WidgetsBindingObserver, UnfocusWithKeyboard {
  final _name = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _nameFocus = FocusNode();
  final _heightFocus = FocusNode();
  final _weightFocus = FocusNode();

  /// Nothing is chosen for the person: these wait for a tap.
  Sex? _sex;
  DateTime? _birthDate;
  UnitSystem? _units;

  @override
  void initState() {
    super.initState();
    for (final Listenable c in [_name, _height, _weight, _nameFocus, _heightFocus, _weightFocus]) {
      c.addListener(() => setState(() {}));
    }
  }

  final _scroll = ScrollController();
  final _stepKeys = {for (final s in _Step.values) s: GlobalKey()};
  _Step? _shown = _Step.name;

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
  List<FocusNode> get typingFields => [_nameFocus, _heightFocus, _weightFocus];

  @override
  void dispose() {
    _scroll.dispose();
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
      _name.text.trim().isNotEmpty &&
      _sex != null &&
      _birthDate != null &&
      _units != null &&
      _filled(_height) &&
      _filled(_weight);

  /// The answers given so far, in metric. "Salta" keeps them too; the units
  /// not chosen are the usual ones of the phone's country.
  Profile get _profile {
    final units = _units ?? UnitSystem.of(View.of(context).platformDispatcher.locale.countryCode);
    final metric = units == UnitSystem.metric;
    final height = _filled(_height) ? _parse(_height) : null;
    final weight = _filled(_weight) ? _parse(_weight) : null;
    return Profile(
      name: _name.text.trim(),
      sex: _sex,
      birthDate: _birthDate,
      units: units,
      heightCm: height == null || metric ? height : Units.inchToCm(height),
      weightKg: weight == null || metric ? weight : Units.lbToKg(weight),
    );
  }

  @override
  Widget build(BuildContext context) => GuideVeil(
        active: true,
        // Lighter than in the guide: these are questions of one form.
        shade: 0.45,
        child: _screen(context),
      );

  Widget _screen(BuildContext context) {
    final l = context.l10n;
    final units = _units;
    final step = _step;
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
                    _Greeting(name: _name.text.trim()),
                    const SizedBox(height: 8),
                    Text(
                      l.onboardingBody,
                      style: const TextStyle(fontSize: 14, height: 1.5, color: StillsetColors.textSecondary),
                    ),
                    ])),
                    const SizedBox(height: 26),
                    GuideSpot(on: _name.text.trim().isNotEmpty, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SectionLabel(l.name),
                    const SizedBox(height: 8),
                    halo(
                      _Step.name,
                      TextField(
                        key: const Key('onboarding.name'),
                        controller: _name,
                        focusNode: _nameFocus,
                        textCapitalization: TextCapitalization.words,
                        // On to the gender, which is not typed: the keyboard
                        // closes, and does not jump to the height.
                        textInputAction: TextInputAction.next,
                        onEditingComplete: stopTyping,
                        style: const TextStyle(fontSize: 17),
                      ),
                    ),
                    ])),
                    const SizedBox(height: 18),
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
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 6),
              child: halo(
                _Step.start,
                GradientButton(
                  label: l.start,
                  onPressed: _complete ? () => widget.onDone(_profile) : null,
                ),
                radius: 30,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              // Never in the shade: skipping is as good an answer.
              child: TextButton(
                key: const Key('onboarding.skip'),
                onPressed: () => widget.onDone(_profile),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: GuideSpot(
                    on: true,
                    child: Text(l.skip, style: const TextStyle(fontSize: 16, color: StillsetColors.textSecondary)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Ciao!", then "Ciao, Alberto!" while the name is typed. Always one line of
/// the same height, so the field below never moves: a long name makes the
/// text smaller, and a very long one is cut.
class _Greeting extends StatelessWidget {
  const _Greeting({required this.name});

  final String name;

  static const _size = 32.0;

  /// As small as the text gets, also with large system text: a whole name
  /// reads better than a big half.
  static const _smallest = 20.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final style = DefaultTextStyle.of(context).style.merge(StillsetFonts.heading(_size));
    final scaler = MediaQuery.textScalerOf(context);
    final full = name.isEmpty ? l.onboardingTitle : l.onboardingTitleNamed(name);
    return LayoutBuilder(
      builder: (context, box) {
        Size measure(String text) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: Directionality.of(context),
            textScaler: scaler,
            maxLines: 1,
          )..layout();
          final size = painter.size;
          painter.dispose();
          return size;
        }

        final widest = box.maxWidth * scaler.scale(_size) / _smallest;
        var shown = full;
        // Cut the name and not the end of the sentence.
        for (var left = name.characters; measure(shown).width > widest && left.length > 1;) {
          left = left.skipLast(1);
          shown = l.onboardingTitleNamed('${left.toString().trimRight()}…');
        }
        return SizedBox(
          height: measure(l.onboardingTitle).height,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              shown,
              key: const Key('onboarding.greeting'),
              semanticsLabel: full,
              style: StillsetFonts.heading(_size),
              maxLines: 1,
              softWrap: false,
            ),
          ),
        );
      },
    );
  }
}
