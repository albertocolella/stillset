import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/above_ring.dart';
import '../widgets/choice_ring.dart';
import '../widgets/common.dart';
import '../widgets/days_ring.dart';
import '../widgets/format.dart';
import '../widgets/number_ring.dart';
import '../widgets/ring_page.dart';
import 'exercise_picker_screen.dart';

enum _Step { gender, units, height, weight, birthYear, name, days, exercises }

/// What the first launch gives: the person, and the first routine with its
/// weekdays, 1 to 7. No routine for someone who left before it was ready.
typedef FirstAnswers = ({Profile profile, Routine? routine, Set<int> days});

/// The first launch, one question at a time, told by the ring: two choices
/// and three numbers to turn. Then the first routine: its name, the days it is for
/// and its exercises. What is asked about the person is needed,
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
  bool _writeAtOnce = false;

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
    _name?.dispose();
    super.dispose();
  }

  void _go(int by) {
    FocusManager.instance.primaryFocus?.unfocus();
    final i = _steps.indexOf(_step) + by;
    if (i < 0) return widget.onFirstBack?.call();
    if (i >= _steps.length) return _finish();
    if (_steps[i] == _Step.name) {
      // The first time the keyboard is open at once, and what is written takes
      // the place of the name given by the app.
      _writeAtOnce = _name == null;
      final name = context.l10n.myRoutine;
      _name ??= TextEditingController.fromValue(TextEditingValue(
        text: name,
        selection: TextSelection(baseOffset: 0, extentOffset: name.length),
      ));
    }
    // The list of the exercises already draws the figure of the profile.
    if (_steps[i] == _Step.exercises) AppScope.of(context).profile = _profile;
    widget.onRoutine?.call(_steps[i].index > _Step.birthYear.index);
    setState(() => _step = _steps[i]);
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
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  children: [
                    Semantics(
                      header: true,
                      child: Text(l.firstExercisesTitle, textAlign: TextAlign.center, style: StillsetFonts.heading(26)),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.firstExercisesBody(_name!.text.trim()),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, height: 1.35, color: StillsetColors.textSecondary),
                    ),
                  ],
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
    final slide = l.slideToChoose(l.goOn);
    final turn = l.turnToChoose(l.goOn);
    final (title, body, note) = switch (_step) {
      _Step.gender => (l.yourGender, slide, l.onboardingBody),
      _Step.units => (l.yourUnits, slide, l.yourUnitsBody),
      _Step.height => (l.yourHeight, turn, null),
      _Step.weight => (l.yourWeight, l.yourWeightBody, null),
      _Step.birthYear => (l.yourBirthYear, turn, l.yourBirthYearBody),
      _Step.days => (l.firstDaysTitle, l.firstDaysBody, l.firstDaysNote(l.tabWeek)),
      _Step.exercises || _Step.name => (l.firstRoutineTitle, l.firstRoutineBody, l.firstRoutineNote),
    };
    OutlineInputBorder box(Color color, double width) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: color, width: width));
    final number = switch (_step) { _Step.height || _Step.weight || _Step.birthYear => true, _ => false };
    return RingPage(
      // A new page for each step: the ring fills from the start.
      key: ValueKey(_step),
      head: head,
      title: title,
      body: body,
      note: note,
      writing: _step == _Step.name,
      ringExtra: number ? NumberRing.buttons : 0,
      ring: (context, width) => switch (_step) {
        _Step.gender => ChoiceRing<Sex>(
            label: l.yourGender,
            width: width,
            options: {Sex.female: l.female, Sex.male: l.male, Sex.nonBinary: l.nonBinary},
            chosen: _sex,
            onChanged: (v) => setState(() => _sex = v),
          ),
        _Step.units => ChoiceRing<UnitSystem>(
            label: l.yourUnits,
            width: width,
            options: {UnitSystem.metric: l.unitsMetric, UnitSystem.imperial: l.unitsImperial},
            chosen: _units,
            onChanged: (v) => setState(() {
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
        _Step.exercises || _Step.name => _WithNext(
          onNext: _answered && RingPage.hasButtonInRing(context, width) ? () => _go(1) : null,
          child: FillingRing(
              progress: 1,
              colors: StillsetColors.set.work,
              // The name is what the ring holds, in a box that says it can be
              // written.
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.2,
                child: SizedBox(
                  width: width * .78,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.edit_rounded, size: 16, color: StillsetColors.work),
                            const SizedBox(width: 6),
                            Flexible(child: Text(l.routineName, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: StillsetColors.work))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Semantics(
                        label: l.routineName,
                        child: TextField(
                          key: const Key('onboarding.name'),
                          controller: _name,
                          autofocus: _writeAtOnce,
                          maxLength: 40,
                          minLines: 1,
                          maxLines: 3,
                          textAlign: TextAlign.center,
                          textCapitalization: TextCapitalization.sentences,
                          keyboardType: TextInputType.text,
                          textInputAction: TextInputAction.next,
                          // A long one stays whole.
                          style: StillsetFonts.heading(_name!.text.length > 16 ? 18 : 26).copyWith(height: 1.2),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: StillsetColors.surfaceRaised,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                            border: box(StillsetColors.textTertiary, 1.5),
                            enabledBorder: box(StillsetColors.textTertiary, 1.5),
                            focusedBorder: box(StillsetColors.work, 2),
                          ),
                          onChanged: (_) => setState(() {}),
                          // The keyboard's own key goes on too.
                          onEditingComplete: () {
                            if (_answered) _go(1);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ),
      },
      // Only once there is something to go on with.
      bottom: _answered
          ? GradientButton(
              key: const Key('onboarding.next'),
              label: l.goOn,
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

/// While the keyboard is over the button at the bottom, there is one inside
/// the ring, below the field.
class _WithNext extends StatelessWidget {
  const _WithNext({required this.onNext, required this.child});

  final VoidCallback? onNext;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: [
          child,
          if (onNext != null)
            Transform.translate(
              offset: const Offset(0, RingPage.buttonInRing),
              child: FilledButton(
                key: const Key('onboarding.nextInRing'),
                onPressed: onNext,
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44), padding: const EdgeInsets.symmetric(horizontal: 24)),
                child: Text(context.l10n.goOn, style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600)),
              ),
            ),
        ],
      );
}
