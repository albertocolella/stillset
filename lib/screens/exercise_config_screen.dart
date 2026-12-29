import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../l10n/side_names.dart';
import '../widgets/sides.dart';
import '../models/sides.dart';
import '../data/local_store.dart';
import '../models/exercise.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/swipe_peek.dart';
import '../widgets/type_number.dart';
import 'alternatives_sheet.dart';
import 'exercise_sheet.dart';
import '../workout/workout_engine.dart';

/// What the config screen hands back: the changed exercise, or a removal.
class ExerciseEdit {
  const ExerciseEdit.changed(RoutineExercise this.exercise) : removed = false;
  const ExerciseEdit.removed() : exercise = null, removed = true;

  final RoutineExercise? exercise;
  final bool removed;
}

/// Sets of one exercise in a routine: reps or time, weight per set, rest
/// between sets and a note. "Fatto" hands the result back.
class ExerciseConfigScreen extends StatefulWidget {
  const ExerciseConfigScreen({
    super.key,
    required this.exercise,
    required this.units,
    required this.routineRest,
    this.hasNext = false,
  });

  final RoutineExercise exercise;
  final UnitSystem units;

  /// The routine's rest between sets, used while the exercise has none of its own.
  final Duration routineRest;

  /// Whether another exercise follows, so the two can make a superset.
  final bool hasNext;

  @override
  State<ExerciseConfigScreen> createState() => _ExerciseConfigScreenState();
}

class _ExerciseConfigScreenState extends State<ExerciseConfigScreen> {
  late RoutineExercise _e = widget.exercise;
  late final _note = TextEditingController(text: widget.exercise.note ?? '');

  /// A treadmill has its incline in the place of the weight.
  late final bool _hasIncline = AppScope.maybeOf(context)?.exerciseById(_e.exerciseId)?.hasIncline ?? false;

  double? _loadOf(int i) => _hasIncline ? _e.sets[i].incline : _e.sets[i].weightKg;

  /// The value being changed, by its set, and the later sets that were the same
  /// when it began: they change with it. Kept until another value is touched,
  /// so that going past the value of a different set does not take it along.
  ({int set, bool load, Set<int> alike})? _editing;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _setKind(ExerciseKind kind) {
    if (kind == _e.kind) return;
    _editing = null;
    setState(
      () => _e = _e.copyWith(
        kind: kind,
        sets: [
          for (final s in _e.sets) s.withKind(kind),
        ],
      ),
    );
  }

  Future<void> _swap() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final state = AppScope.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final other = await showAlternatives(context, exercise: _e);
    if (other == null || other.id == _e.exerciseId || !mounted) return;
    setState(() {
      _e = _e.swappedFor(other, entry: state.exerciseById(_e.exerciseId), languageCode: language);
      _note.clear();
    });
  }

  /// Changes set [i], and the later ones of the same type that had the same
  /// reps or time, or the same weight or incline for [load].
  void _setAlike(int i, PlannedSet Function(PlannedSet s) change, {required bool load}) {
    var editing = _editing;
    if (editing == null || editing.set != i || editing.load != load) {
      final from = _e.sets[i];
      bool same(PlannedSet s) =>
          s.type == from.type &&
          (load ? s.hasLoadOf(from) : s.reps == from.reps && s.duration == from.duration);
      editing = (
        set: i,
        load: load,
        alike: {
          for (var j = i + 1; j < _e.sets.length; j++)
            if (same(_e.sets[j])) j,
        },
      );
    }
    setState(() {
      _editing = editing;
      _e = _e.copyWith(sets: [
        for (final (j, s) in _e.sets.indexed) j == i || editing!.alike.contains(j) ? change(s) : s,
      ]);
    });
  }

  void _setReps(int i, int reps) =>
      _setAlike(i, (s) => s.withReps(reps), load: false);

  Future<void> _typeReps(int i) async {
    final typed = await typeNumber(context, label: context.l10n.repsOfSet(i + 1), text: '${_e.sets[i].reps}');
    if (typed != null && mounted) _setReps(i, typed.round().clamp(1, 999));
  }

  Future<void> _typeLoad(int i) async {
    final fmt = Fmt.of(context), now = _loadOf(i);
    final typed = await typeNumber(
      context,
      label: _hasIncline ? context.l10n.inclineOfSet(i + 1) : context.l10n.weightOfSet(i + 1),
      text: now == null ? '' : fmt.number(_hasIncline ? now : Fmt.weightValue(now, widget.units)),
      unit: _hasIncline ? '%' : Fmt.weightUnit(widget.units),
      decimal: true,
    );
    if (typed == null || !mounted) return;
    _setLoad(i, _hasIncline ? Fmt.typedIncline(typed) : Fmt.typedWeight(typed, widget.units));
  }

  Duration get _rest => _e.restBetweenSets ?? widget.routineRest;

  /// Back to following the routine when the value matches it again.
  void _setRest(Duration d) =>
      setState(() => _e = _e.copyWith(restBetweenSets: () => d == widget.routineRest ? null : d));

  void _setAt(int i, PlannedSet s) => setState(() {
    final sets = [..._e.sets];
    sets[i] = s;
    _e = _e.copyWith(sets: sets);
  });

  void _stepRest(int direction) =>
      _setRest(nextTimeSetting(_rest, direction, small: const Duration(seconds: 15)));

  void _amount(int i, int delta, [bool large = false]) {
    final s = _e.sets[i];
    if (s.reps != null) {
      _setReps(i, Fmt.nextReps(s.reps!, delta, large: large));
    } else {
      final secs = nextTimeSetting(s.duration!, delta, small: const Duration(seconds: 5)).inSeconds.clamp(5, 3 * 3600);
      _setAlike(i, (s) => s.withDuration(Duration(seconds: secs)), load: false);
    }
  }

  void _load(int i, int delta, [bool large = false]) => _setLoad(
        i,
        _hasIncline
            ? Fmt.nextIncline(_loadOf(i), delta, large: large)
            : Fmt.nextWeight(_loadOf(i), delta, widget.units, large: large),
      );

  /// The weight in kilos, or the incline.
  void _setLoad(int i, double? value) =>
      _setAlike(i, (s) => _hasIncline ? s.withIncline(value) : s.withWeight(value), load: true);

  void _removeSet(int i) {
    setState(() {
      _editing = null;
      _e = _e.copyWith(sets: [..._e.sets]..removeAt(i));
    });
    AppScope.maybeOf(context)?.markSwipeLearned(SwipeRow.sets);
  }

  /// Normal sets are numbered among themselves: R, 1, 2, C, D.
  int _normalNumber(int i) => [for (final s in _e.sets.take(i + 1)) if (s.type == SetType.normal) s].length;

  Future<void> _pickType(int i) async {
    final type = await showModalBottomSheet<SetType>(
      context: context,
      backgroundColor: StillsetColors.surface,
      builder: (context) => SetTypeSheet(setNumber: i + 1, selected: _e.sets[i].type),
    );
    if (type == null) return;
    _editing = null;
    _setAt(i, _e.sets[i].withType(type));
  }

  void _done() {
    final note = _note.text.trim();
    Navigator.of(context).pop(ExerciseEdit.changed(_e.copyWith(note: () => note.isEmpty ? null : note)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final reps = _e.kind == ExerciseKind.reps;
    final removeBackground = SwipeBackground(
      alignment: Alignment.centerRight,
      color: StillsetColors.danger,
      icon: Icons.delete_outline_rounded,
      label: l.delete,
    );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(l.configureExercise, style: StillsetFonts.heading(20))),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
                key: const Key('config.done'),
                onPressed: _done,
                child: Text(l.done, style: const TextStyle(fontSize: 16)),
              ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            children: [
              Expanded(child: Text(context.exerciseName(_e.exerciseId, _e.name), style: StillsetFonts.heading(24))),
              // The person's own exercises can be changed from here too.
              if (AppScope.maybeOf(context)?.exerciseById(_e.exerciseId) case final own? when own.custom)
                IconButton(
                  key: const Key('config.editExercise'),
                  tooltip: l.editExercise,
                  onPressed: () => showExerciseSheet(context, exercise: own),
                  icon: Icon(Icons.edit_outlined, size: 20, color: StillsetColors.textSecondary),
                ),
            ],
          ),
          if (AppScope.maybeOf(context) != null) ...[
            const SizedBox(height: 14),
            AlternativesButton(key: const Key('config.swap'), label: l.replaceWithAlternative, onPressed: _swap),
          ],
          const SizedBox(height: 16),
          SegmentedChoice<ExerciseKind>(
            options: {ExerciseKind.reps: l.reps, ExerciseKind.time: l.timed},
            selected: _e.kind,
            onChanged: _setKind,
          ),
          if (AppScope.maybeOf(context)?.exerciseById(_e.exerciseId)?.isEndurance != true) ...[
            const SizedBox(height: 12),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: SideSettingRow(
                key: const Key('config.sides'),
                title: l.rightAndLeft,
                hint: switch ((_e.onlySide(fmt.sides), _e.startSide(fmt.sides))) {
                  (final only?, _) => fmt.onlySide(only, _e.limb),
                  (_, final start?) => l.startFrom(start),
                  _ => '',
                },
                value: switch (_e.sideMode) {
                  SideMode.oneAtATime => l.sideModeOne,
                  SideMode.alternating => l.sideModeAlternating,
                  SideMode.together || null => l.sideModeTogether,
                },
                onTap: () => showExerciseSides(context, _e, fmt.sides, (e) => setState(() => _e = e)),
              ),
            ),
          ],
          const SizedBox(height: 20),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(
            children: [
              const SizedBox(width: 48, child: SectionLabel('#')),
              Expanded(flex: 5, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: SectionLabel(switch ((reps, _e.isOneAtATime)) {
                (true, false) => l.reps,
                (true, true) => l.repsPerSide,
                (false, false) => l.duration,
                (false, true) => l.durationPerSide,
              })))),
              Expanded(flex: 6, child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: SectionLabel(_hasIncline ? l.incline : l.weight)))),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < _e.sets.length; i++)
            SwipePeek(
              key: ValueKey('peek$i'),
              row: SwipeRow.sets,
              enabled: i == 0 && _e.sets.length > 1,
              background: removeBackground,
              child: Dismissible(
                // Keys change with the count, so a removed row never reappears.
                key: ValueKey('set$i-${_e.sets.length}'),
                direction: _e.sets.length > 1 ? DismissDirection.endToStart : DismissDirection.none,
                background: removeBackground,
                onDismissed: (_) => _removeSet(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: SetTypeBadge(
                          key: Key('config.type.$i'),
                          type: _e.sets[i].type,
                          number: _normalNumber(i),
                          semanticLabel: l.setTypeOfSet(i + 1),
                          onTap: () => _pickType(i),
                        ),
                      ),
                      Expanded(
                        flex: 5,
                        child: Center(
                          child: FittedBox(
                            child: ValueStepper(
                              key: Key('config.amount.$i'),
                              value: reps ? '${_e.sets[i].reps}' : Fmt.duration(_e.sets[i].duration!),
                              semanticLabel: reps ? l.repsOfSet(i + 1) : l.durationOfSet(i + 1),
                              width: 52,
                              onMinus: () => _amount(i, -1),
                              onPlus: () => _amount(i, 1),
                              onHeld: (direction, large) => _amount(i, direction, large),
                              onType: reps ? () => _typeReps(i) : null,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 6,
                        child: Center(
                          child: FittedBox(
                            child: ValueStepper(
                              key: Key('config.weight.$i'),
                              value: switch (_loadOf(i)) {
                                null => '—',
                                final v when _hasIncline => fmt.incline(v),
                                final v => fmt.number(Fmt.weightValue(v, widget.units)),
                              },
                              unit: _hasIncline || _loadOf(i) == null ? null : Fmt.weightUnit(widget.units),
                              semanticLabel: _hasIncline ? l.inclineOfSet(i + 1) : l.weightOfSet(i + 1),
                              width: 84,
                              onMinus: _loadOf(i) == null ? null : () => _load(i, -1),
                              onPlus: () => _load(i, 1),
                              onHeld: (direction, large) => _load(i, direction, large),
                              onType: () => _typeLoad(i),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              [reps ? l.tapNumbersHint : l.tapSetNumberHint, if (_e.sets.length > 1) l.swipeToRemoveSet].join(' · '),
              style: TextStyle(fontSize: 12, color: StillsetColors.textTertiary),
            ),
          ),
          ]),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('config.addSet'),
            onPressed: () => setState(() {
              _editing = null;
              _e = _e.copyWith(sets: [..._e.sets, _e.sets.last]);
            }),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              side: BorderSide(color: StillsetColors.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(l.addSet),
          ),
          const SizedBox(height: 20),
          SurfaceCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.restBetweenSets, style: const TextStyle(fontSize: 15)),
                      if (_e.restBetweenSets == null)
                        Text(l.sameAsRoutine, style: TextStyle(fontSize: 12, color: StillsetColors.textSecondary))
                      else
                        GestureDetector(
                          key: const Key('config.useRoutineRest'),
                          onTap: () => setState(() => _e = _e.copyWith(restBetweenSets: () => null)),
                          child: Text(
                            l.useRoutineRest(Fmt.duration(widget.routineRest)),
                            style: TextStyle(fontSize: 12, color: StillsetColors.work),
                          ),
                        ),
                    ],
                  ),
                ),
                ValueStepper(
                  key: const Key('config.rest'),
                  value: Fmt.duration(_rest),
                  semanticLabel: l.restBetweenSets,
                  width: 56,
                  onMinus: _rest.inSeconds <= 0 ? null : () => _stepRest(-1),
                  onPlus: _rest.inMinutes >= 10 ? null : () => _stepRest(1),
                ),
              ],
            ),
          ),
          if (widget.hasNext) ...[
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('config.linkNext'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              secondary: const Icon(Icons.link_rounded),
              title: Text(l.linkToNext),
              subtitle: Text(l.linkToNextHint),
              value: _e.linkedToNext,
              onChanged: (v) => setState(() => _e = _e.copyWith(linkedToNext: v)),
            ),
          ],
          const SizedBox(height: 20),
          SectionLabel(l.notes),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(hintText: l.notesHint),
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(const ExerciseEdit.removed()),
            style: TextButton.styleFrom(foregroundColor: StillsetColors.danger),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(l.removeFromRoutine),
          ),
        ],
      ),
    );
  }
}

/// The set's number, or a coloured letter for warm-up, failure and drop
/// sets. Tapping it changes the type.
class SetTypeBadge extends StatelessWidget {
  const SetTypeBadge({super.key, required this.type, required this.number, this.onTap, this.semanticLabel});

  final SetType type;

  /// Shown for a normal set.
  final int number;
  final VoidCallback? onTap;
  final String? semanticLabel;

  static Color colorOf(SetType type) => switch (type) {
        SetType.normal => StillsetColors.textSecondary,
        SetType.warmUp => StillsetColors.amber,
        SetType.failure => StillsetColors.danger,
        SetType.drop => StillsetColors.rest,
      };

  static String letterOf(BuildContext context, SetType type, int number) {
    final l = context.l10n;
    return switch (type) {
      SetType.normal => '$number',
      SetType.warmUp => l.setTypeWarmUpShort,
      SetType.failure => l.setTypeFailureShort,
      SetType.drop => l.setTypeDropShort,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = colorOf(type);
    final normal = type == SetType.normal;
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        // A bordered button like the other controls, so it reads as
        // something to tap.
        child: Container(
          width: 40,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: normal ? null : color.withValues(alpha: 0.14),
            border: Border.all(color: normal ? StillsetColors.border : color.withValues(alpha: 0.5)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            letterOf(context, type, number),
            style: TextStyle(
              color: normal ? StillsetColors.textPrimary : color,
              fontWeight: normal ? FontWeight.w500 : FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// The four set types, each with what it means; pops the one tapped.
class SetTypeSheet extends StatelessWidget {
  const SetTypeSheet({super.key, required this.setNumber, required this.selected});

  final int setNumber;
  final SetType selected;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final options = {
      SetType.normal: (l.setTypeNormal, l.setTypeNormalHint),
      SetType.warmUp: (l.setTypeWarmUp, l.setTypeWarmUpHint),
      SetType.failure: (l.setTypeFailure, l.setTypeFailureHint),
      SetType.drop: (l.setTypeDrop, l.setTypeDropHint),
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SectionLabel(l.setN(setNumber)),
            ),
            const SizedBox(height: 8),
            for (final MapEntry(key: type, value: (title, hint)) in options.entries)
              ListTile(
                key: Key('setType.${type.name}'),
                leading: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: type == SetType.normal
                        ? StillsetColors.surfaceRaised
                        : SetTypeBadge.colorOf(type).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    SetTypeBadge.letterOf(context, type, 1),
                    style: TextStyle(fontSize: 16, color: SetTypeBadge.colorOf(type), fontWeight: FontWeight.w700),
                  ),
                ),
                title: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                subtitle: Text(hint, style: TextStyle(color: StillsetColors.textSecondary)),
                trailing: type == selected ? Icon(Icons.check_rounded, color: StillsetColors.work) : null,
                onTap: () => Navigator.of(context).pop(type),
              ),
          ],
        ),
      ),
    );
  }
}
