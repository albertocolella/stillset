import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/above_ring.dart';
import '../widgets/common.dart';
import '../widgets/days_ring.dart';
import '../widgets/format.dart';
import '../widgets/number_ring.dart';
import '../widgets/ring_page.dart';
import 'exercise_picker_screen.dart';

enum _Step { gender, units, height, weight, birthYear, days, exercises, name }

/// What the first launch gives: the person, and the first routine with its
/// weekdays, 1 to 7. No routine for someone who left before it was ready.
typedef FirstAnswers = ({Profile profile, Routine? routine, Set<int> days});

/// The first launch, one question at a time, told by the ring: two choices
/// inside it, three numbers to turn, the days to tap. Then the exercises and
/// the name of the first routine. What is asked about the person is needed,
/// and can be changed later from the profile.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.withRoutine = true, this.stepsAfter = 0, this.onFirstBack, this.onRoutine, required this.onDone});

  /// False for someone who has left the tutorial: only the questions about
  /// the person. Turned off past those, it ends at once.
  final bool withRoutine;

  /// How many more there are once this is done, for the bars at the top.
  final int stepsAfter;

  /// Back from the first question.
  final VoidCallback? onFirstBack;

  /// Whether the step in sight is about the first routine.
  final ValueChanged<bool>? onRoutine;
  final ValueChanged<FirstAnswers> onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  _Step _step = _Step.gender;

  /// Nothing is chosen for the person: these wait for a touch.
  Sex? _sex;
  UnitSystem? _units;
  double? _height;
  double? _weight;
  double? _born;
  Set<int> _days = {};
  final _exercises = <Exercise>[];
  TextEditingController? _name;

  /// Goes on by itself after a choice in the ring, once it has filled.
  Timer? _next;
  bool _done = false;

  List<_Step> get _steps =>
      widget.withRoutine ? _Step.values : _Step.values.sublist(0, _Step.birthYear.index + 1);

  @override
  void didUpdateWidget(OnboardingScreen old) {
    super.didUpdateWidget(old);
    if (_steps.contains(_step)) return;
    // Everything about the person is there already.
    WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
  }

  @override
  void dispose() {
    _next?.cancel();
    _name?.dispose();
    super.dispose();
  }

  void _go(int by) {
    _next?.cancel();
    FocusManager.instance.primaryFocus?.unfocus();
    final i = _steps.indexOf(_step) + by;
    if (i < 0) return widget.onFirstBack?.call();
    if (i >= _steps.length) return _finish();
    if (_steps[i] == _Step.name) _name ??= TextEditingController(text: context.l10n.myRoutine);
    // The list of the exercises already draws the figure of the profile.
    if (_steps[i] == _Step.exercises) AppScope.of(context).profile = _profile;
    widget.onRoutine?.call(_steps[i].index > _Step.birthYear.index);
    setState(() => _step = _steps[i]);
  }

  void _choose(VoidCallback change) {
    HapticFeedback.selectionClick();
    setState(change);
    _next?.cancel();
    _next = Timer(
      MediaQuery.disableAnimationsOf(context) ? const Duration(milliseconds: 200) : const Duration(milliseconds: 750),
      () => _go(1),
    );
  }

  /// In metric, once the questions about the person are answered.
  Profile get _profile {
    final metric = _units == UnitSystem.metric;
    return Profile(
      name: '',
      sex: _sex,
      birthDate: BirthDate(_born!.round()),
      units: _units!,
      heightCm: metric ? _height! : Units.inchToCm(_height!),
      weightKg: metric ? _weight! : Units.lbToKg(_weight!),
    );
  }

  Routine _routine(BuildContext context) => Routine(
        id: _id,
        name: _name!.text.trim(),
        exercises: [
          for (final e in _exercises)
            RoutineExercise.fromExercise(e, languageCode: Localizations.localeOf(context).languageCode),
        ],
      );
  late final _id = AppState.newId('routine');

  void _finish() {
    if (_done || !mounted) return;
    _done = true;
    widget.onDone((
      profile: _profile,
      routine: widget.withRoutine ? _routine(context) : null,
      days: widget.withRoutine ? {for (final d in _days) d + 1} : const {},
    ));
  }

  bool get _answered => switch (_step) {
        _Step.gender => _sex != null,
        _Step.units => _units != null,
        _Step.height => _height != null,
        _Step.weight => _weight != null,
        _Step.birthYear => _born != null,
        _Step.days => _days.isNotEmpty,
        _Step.exercises => _exercises.isNotEmpty,
        _Step.name => _name!.text.trim().isNotEmpty,
      };

  @override
  Widget build(BuildContext context) {
    final first = _step == _steps.first;
    return PopScope(
      canPop: first,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(-1);
      },
      child: _page(context),
    );
  }

  Widget _page(BuildContext context) {
    final l = context.l10n;
    final head = StepsHead(
      step: _steps.indexOf(_step),
      of: _steps.length + widget.stepsAfter,
      onBack: _step == _steps.first && widget.onFirstBack == null ? null : () => _go(-1),
    );
    if (_step == _Step.exercises) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Padding(padding: RingPage.padding, child: SizedBox(height: 48, child: head)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Semantics(
                  header: true,
                  child: Text(l.firstExercisesTitle, textAlign: TextAlign.center, style: StillsetFonts.heading(26)),
                ),
              ),
              Expanded(child: ExercisePickerScreen.embedded(picked: _exercises, onDone: () => _go(1))),
            ],
          ),
        ),
      );
    }
    final fmt = Fmt.of(context);
    final metric = _units != UnitSystem.imperial;
    final (title, body) = switch (_step) {
      _Step.gender => (l.yourGender, l.onboardingBody),
      _Step.units => (l.yourUnits, l.yourUnitsBody),
      _Step.height => (l.yourHeight, l.yourHeightBody),
      _Step.weight => (l.yourWeight, l.yourWeightBody),
      _Step.birthYear => (l.yourBirthYear, l.yourBirthYearBody),
      _Step.days => (l.firstDaysTitle, l.firstDaysBody),
      _Step.exercises || _Step.name => (l.firstRoutineTitle, l.firstRoutineBody),
    };
    final number = switch (_step) { _Step.height || _Step.weight || _Step.birthYear => true, _ => false };

    // Only once there is something to go on with.
    final asksForIt = _step != _Step.gender && _step != _Step.units;
    return RingPage(
      // A new page for each step: the ring fills from the start.
      key: ValueKey(_step),
      head: head,
      title: title,
      body: body,
      ringExtra: number ? NumberRing.buttons : 0,
      ring: (context, width) => switch (_step) {
        _Step.gender => _Choices<Sex>(
            options: {Sex.female: l.female, Sex.male: l.male, Sex.nonBinary: l.nonBinary},
            chosen: _sex,
            onChosen: (v) => _choose(() => _sex = v),
          ),
        _Step.units => _Choices<UnitSystem>(
            options: {UnitSystem.metric: l.unitsMetric, UnitSystem.imperial: l.unitsImperial},
            chosen: _units,
            onChosen: (v) => _choose(() {
              // The numbers given were in the other ones.
              if (v != _units) _height = _weight = null;
              _units = v;
            }),
          ),
        _Step.height => NumberRing(
            label: l.yourHeight,
            width: width,
            scale: metric
                ? const RingScale(start: 120, turn: 100, end: 219, mark: 20, unit: 'cm')
                : const RingScale(start: 48, turn: 36, end: 86, mark: 6, unit: 'in'),
            value: _height,
            onChanged: (v) => setState(() => _height = v),
          ),
        _Step.weight => NumberRing(
            label: l.yourWeight,
            width: width,
            scale: metric
                ? const RingScale(start: 30, turn: 150, end: 300, mark: 30, unit: 'kg', tenths: true)
                : const RingScale(start: 60, turn: 300, end: 660, mark: 60, unit: 'lb', tenths: true),
            value: _weight,
            onChanged: (v) => setState(() => _weight = v),
          ),
        _Step.birthYear => NumberRing(
            label: l.yourBirthYear,
            width: width,
            scale: _years,
            value: _born,
            onChanged: (v) => setState(() => _born = v),
          ),
        _Step.days => DaysRing(
            letters: [for (var d = 1; d <= 7; d++) fmt.weekdayLetter(d)],
            names: [for (var d = 1; d <= 7; d++) fmt.weekday(d)],
            chosen: _days,
            onChanged: (days) => setState(() => _days = days),
            child: Column(
              children: [
                Text('${_days.length}', style: StillsetFonts.heading(48).copyWith(height: 1.1)),
                Text(l.daysWord(_days.length), style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
              ],
            ),
          ),
        _Step.exercises || _Step.name => FillingRing(
            progress: 1,
            colors: StillsetColors.set.work,
            child: RingText(
              '${(_routine(context).estimatedDuration().inSeconds / 60).ceil()}',
              unit: l.minutesWord,
            ),
          ),
      },
      below: _step != _Step.name
          ? null
          : Column(
              children: [
                const SizedBox(height: 14),
                TextField(
                  key: const Key('onboarding.name'),
                  controller: _name,
                  maxLength: 40,
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  style: StillsetFonts.weight(const TextStyle(fontSize: 17), FontWeight.w600),
                  decoration: InputDecoration(labelText: l.routineName, counterText: ''),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 10),
                Text(
                  '${l.exerciseCount(_exercises.length)} · ${[for (final d in _days.toList()..sort()) fmt.weekday(d + 1)].join(', ')}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                ),
              ],
            ),
      bottom: asksForIt && _answered
          ? GradientButton(
              key: const Key('onboarding.next'),
              label: _step == _Step.name ? l.save : l.goOn,
              onPressed: () => _go(1),
            )
          : const SizedBox.shrink(),
    );
  }

  /// The younger, the less there is to turn.
  static final _years = () {
    final start = (DateTime.now().year - 5) ~/ 10 * 10.0;
    return RingScale(start: start, turn: 100, end: start - 99, mark: 20);
  }();
}

/// One of a few answers, inside the ring that fills when it is given.
class _Choices<T> extends StatelessWidget {
  const _Choices({required this.options, required this.chosen, required this.onChosen});

  final Map<T, String> options;
  final T? chosen;
  final ValueChanged<T> onChosen;

  @override
  Widget build(BuildContext context) => FillingRing(
        progress: chosen == null ? 0 : 1,
        colors: StillsetColors.set.work,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: SizedBox(
            width: 180,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final MapEntry(:key, :value) in options.entries)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: _choice(value, key == chosen, () => onChosen(key)),
                  ),
              ],
            ),
          ),
        ),
      );

  Widget _choice(String text, bool on, VoidCallback onTap) => Semantics(
        inMutuallyExclusiveGroup: true,
        checked: on,
        button: true,
        child: Material(
          color: on ? Color.alphaBlend(StillsetColors.work.withValues(alpha: .2), StillsetColors.surface) : StillsetColors.surfaceRaised,
          borderRadius: BorderRadius.circular(26),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 50, minWidth: double.infinity),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: StillsetFonts.weight(
                  TextStyle(fontSize: text.length > 16 ? 14 : 17, height: 1.25, color: on ? StillsetColors.work : StillsetColors.textPrimary),
                  FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );
}
