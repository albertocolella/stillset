import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../widgets/sides.dart';
import '../models/sides.dart';
import '../data/local_store.dart';
import '../models/exercise.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/day_circles.dart';
import '../widgets/exercise_photo.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/guide_veil.dart';
import '../widgets/format.dart';
import '../widgets/swipe_peek.dart';
import 'exercise_config_screen.dart';
import 'exercise_detail_screen.dart';
import 'exercise_picker_screen.dart';
import '../widgets/whole_words.dart';
import '../workout/workout_engine.dart';

/// Create or change a routine: name, rests, the "Pronto" countdown and the
/// exercises in order. Nothing is saved until "Salva".
class RoutineEditorScreen extends StatefulWidget {
  const RoutineEditorScreen({super.key, this.routine, this.days = const {}, required this.units});

  /// The routine to change, or null for a new one.
  final Routine? routine;

  /// The weekdays a new routine starts with.
  final Set<int> days;
  final UnitSystem units;

  @override
  State<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends State<RoutineEditorScreen>
    with WidgetsBindingObserver, UnfocusWithKeyboard {
  late Routine _draft = widget.routine ?? Routine(id: AppState.newId('routine'), name: '', exercises: const []);
  late final _name = TextEditingController(text: _draft.name);
  late final _nameFocus = FocusNode()..addListener(() => setState(() {}));

  @override
  List<FocusNode> get typingFields => [_nameFocus];

  final _scroll = ScrollController();

  /// "Next" on the keyboard was pressed: once the keyboard is gone, the
  /// button to add an exercise comes into view.
  bool _leadsToAdd = false;

  void _nameDone() {
    stopTyping();
    // With exercises already there, the person is only changing the name.
    _leadsToAdd = _draft.exercises.isEmpty;
    _leadToAdd();
  }

  void _leadToAdd() {
    if (!_leadsToAdd || View.of(context).viewInsets.bottom > 0) return;
    _leadsToAdd = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (_scroll.offset >= end) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(end);
      } else {
        _scroll.animateTo(end, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  void didChangeMetrics() {
    super.didChangeMetrics();
    _leadToAdd();
  }

  bool _dirty = false;

  /// The weekdays it is on; null until they are changed.
  Set<int>? _chosenDays;

  Set<int> _days(AppState state) =>
      _chosenDays ??
      (_isNew
          ? widget.days
          : {
              for (var d = 1; d <= 7; d++)
                if (state.weekPlan.forWeekday(d).routineIds.contains(_draft.id)) d,
            });

  /// The rests, the countdown, the rounds and the warm-up are folded away
  /// each time the screen opens: most of the time one comes for the exercises.
  bool _optionsOpen = false;

  /// The first row has shown that it can be swiped, even if another one has
  /// taken its place since.
  bool _peeked = false;

  /// A stable key for each exercise row, so swiping one away doesn't
  /// confuse it with a copy of the same exercise next to it.
  late final List<int> _rowIds = [for (var i = 0; i < _draft.exercises.length; i++) i];
  late int _nextRowId = _rowIds.length;

  bool get _isNew => widget.routine == null;
  bool get _canSave => _name.text.trim().isNotEmpty && _draft.exercises.isNotEmpty;

  void _change(Routine r) => setState(() {
    _draft = r;
    _dirty = true;
  });

  /// The days changed here that have a one-off change this week, which stays.
  List<int> get _keptThisWeek {
    final chosen = _chosenDays;
    if (chosen == null) return const [];
    final week = AppScope.of(context).weekPlan;
    final now = DateTime.now();
    return [
      for (var d = 1; d <= 7; d++)
        if (week.forWeekday(d).routineIds.contains(_draft.id) != chosen.contains(d) &&
            week.hasOverride(DateUtils.addDaysToDate(now, d - now.weekday)))
          d,
    ];
  }

  @override
  void dispose() {
    // "Esercizio tolto" belongs to this screen: it goes with it.
    _undoBar?.close();
    _name.dispose();
    _nameFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// The "Esercizio tolto · Annulla" message showing now, if any.
  ScaffoldFeatureController<SnackBar, SnackBarClosedReason>? _undoBar;

  Future<void> _save() async {
    final routine = _draft.copyWith(name: _name.text.trim());
    final state = AppScope.of(context);
    await state.saveRoutine(routine, days: _days(state));
    if (mounted) Navigator.of(context).pop(routine);
  }

  /// Saves a copy of the routine as it is stored and opens it, so it can be
  /// changed right away. Unsaved edits stay here and are asked about first.
  Future<void> _duplicate() async {
    if (_dirty && !await _confirmDiscard()) return;
    if (!mounted) return;
    final state = AppScope.of(context);
    final original = state.routineById(_draft.id) ?? _draft;
    final copy = await state.duplicateRoutine(original, name: context.l10n.copyName(original.name));
    if (!mounted) return;
    setState(() => _dirty = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.routineDuplicated)));
    unawaited(
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => RoutineEditorScreen(routine: copy, units: widget.units),
        ),
      ),
    );
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.deleteRoutineTitle),
        content: Text(context.l10n.deleteRoutineBody(_draft.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: StillsetColors.danger),
            child: Text(context.l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await AppScope.of(context).deleteRoutine(_draft.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.discardTitle),
        content: Text(context.l10n.discardBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(context.l10n.stay)),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text(context.l10n.leave)),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _addExercises() async {
    final picked = await Navigator.of(context)
        .push<List<Exercise>>(MaterialPageRoute(builder: (_) => const ExercisePickerScreen()));
    if (picked == null || picked.isEmpty || !mounted) return;
    final language = Localizations.localeOf(context).languageCode;
    _rowIds.addAll([for (var i = 0; i < picked.length; i++) _nextRowId++]);
    _change(
      _draft.copyWith(
        exercises: [
          ..._draft.exercises,
          for (final e in picked) RoutineExercise.fromExercise(e, languageCode: language),
        ],
      ),
    );
  }

  void _view(int index) {
    final e = _draft.exercises[index];
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExerciseDetailScreen(
          exercise: e,
          catalogEntry: AppScope.of(context).exerciseById(e.exerciseId),
          header: '',
          onNote: (note) => _change(_draft.withNote(index, note)),
          onSwap: (other) => _swap(index, other),
        ),
      ),
    ));
  }

  void _swap(int index, Exercise other) {
    final list = [..._draft.exercises];
    final e = list[index];
    if (other.id == e.exerciseId) return;
    list[index] = e.swappedFor(
      other,
      entry: AppScope.of(context).exerciseById(e.exerciseId),
      languageCode: Localizations.localeOf(context).languageCode,
    );
    _change(_draft.copyWith(exercises: list));
  }

  Future<void> _configure(int index) async {
    final result = await Navigator.of(context).push<ExerciseEdit>(
      MaterialPageRoute(
        builder: (_) => ExerciseConfigScreen(
          exercise: _draft.exercises[index],
          units: widget.units,
          routineRest: _draft.restBetweenSets,
          hasNext: index < _draft.exercises.length - 1,
        ),
      ),
    );
    if (result == null) return;
    final list = [..._draft.exercises];
    if (result.removed) {
      list.removeAt(index);
      _rowIds.removeAt(index);
    } else {
      list[index] = result.exercise!;
    }
    _change(_draft.copyWith(exercises: list));
  }

  void _reorder(int from, int to) {
    final list = [..._draft.exercises];
    final item = list.removeAt(from);
    list.insert(to, item);
    _rowIds.insert(to, _rowIds.removeAt(from));
    _change(_draft.copyWith(exercises: list));
  }

  /// Swipe right: a copy goes right below.
  void _toggleLink(int index) {
    final list = [..._draft.exercises];
    list[index] = list[index].copyWith(linkedToNext: !list[index].linkedToNext);
    _change(_draft.copyWith(exercises: list));
  }

  void _duplicateExercise(int index) {
    final list = [..._draft.exercises]..insert(index + 1, _draft.exercises[index]);
    _rowIds.insert(index + 1, _nextRowId++);
    _change(_draft.copyWith(exercises: list));
  }

  /// Swipe left: out of the draft at once, with "Annulla" in case. Nothing
  /// is lost until the routine is saved.
  void _removeExercise(int index) {
    final removed = _draft.exercises[index];
    final rowId = _rowIds.removeAt(index);
    _change(_draft.copyWith(exercises: [..._draft.exercises]..removeAt(index)));
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final bar = _undoBar = messenger.showSnackBar(
      SnackBar(
        content: Text(context.l10n.exerciseRemoved),
        // With an action the message would otherwise stay until tapped.
        persist: false,
        action: SnackBarAction(
          label: context.l10n.undo,
          onPressed: () {
            if (!mounted) return;
            final at = index.clamp(0, _draft.exercises.length);
            _rowIds.insert(at, rowId);
            _change(_draft.copyWith(exercises: [..._draft.exercises]..insert(at, removed)));
          },
        ),
      ),
    );
    bar.closed.then((_) {
      if (identical(_undoBar, bar)) _undoBar = null;
    });
  }

  @override
  Widget build(BuildContext context) => GuideVeil(active: GuideScope.running(context), child: _screen(context));

  Widget _screen(BuildContext context) {
    final l = context.l10n;
    // The field being typed in has its own lime outline: no halo elsewhere.
    final typing = _nameFocus.hasFocus;
    final unnamed = _name.text.trim().isEmpty;
    final fmt = Fmt.of(context);
    final exercises = _draft.exercises;
    final groups = _draft.groups;
    // Without animations the row can't show it, so it is written.
    final tellSwipe = MediaQuery.disableAnimationsOf(context) && !AppScope.of(context).swipeLearned(SwipeRow.exercises);
    // The guide leaves the exercises in the light also while "Salva" is lit:
    // they can still be changed, and the first one shows how to delete it.
    final guideStep = GuideScope.maybeOf(context)?.step;
    bool rowLit(int i) =>
        !typing && (guideStep == GuideStep.exerciseRow && i == 0 || guideStep == GuideStep.saveRoutine && _canSave);
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          setState(() => _dirty = false);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: StillsetColors.background,
          title: FittedBox(fit: BoxFit.scaleDown, child: Text(_isNew ? l.newRoutine : l.editRoutine, style: StillsetFonts.heading(20))),
          actions: [
            if (!_isNew)
              PopupMenuButton<String>(
                tooltip: l.moreOptions,
                key: const Key('routine.menu'),
                onSelected: (v) => v == 'duplicate' ? _duplicate() : _delete(),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    key: const Key('routine.duplicate'),
                    value: 'duplicate',
                    child: Text(l.duplicateRoutine),
                  ),
                  PopupMenuItem(value: 'delete', child: Text(l.deleteRoutine)),
                ],
              ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GuideHalo(
                step: GuideStep.saveRoutine,
                lights: !typing,
                enabled: _canSave,
                radius: 24,
                // Inside the button: around it the bar would cut the halo.
                gap: -4,
                child: TextButton(
                  key: const Key('routine.save'),
                  onPressed: _canSave ? _save : null,
                  child: Text(l.save, style: const TextStyle(fontSize: 16)),
                ),
              ),
            ),
          ],
        ),
        body: ReorderableListView.builder(
          scrollController: _scroll,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          buildDefaultDragHandles: false,
          onReorderItem: _reorder,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GuideSpot(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SectionLabel(l.routineName),
              const SizedBox(height: 8),
              GuideHalo(
                step: GuideStep.routineName,
                // Lit again if it was left empty: "Salva" needs it.
                through: GuideStep.saveRoutine,
                rewinds: false,
                lights: !typing &&
                    switch (GuideScope.maybeOf(context)?.step) {
                      GuideStep.routineName => true,
                      GuideStep.addExercise || GuideStep.saveRoutine => unnamed,
                      _ => false,
                    },
                radius: 16,
                child: TextField(
                  key: const Key('routine.name'),
                  controller: _name,
                  focusNode: _nameFocus,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onEditingComplete: _nameDone,
                  decoration: InputDecoration(hintText: l.routineNameHint),
                  onChanged: (_) => setState(() => _dirty = true),
                ),
              ),
              ])),
              const SizedBox(height: 10),
              DayCircles(
                days: _days(AppScope.of(context)),
                onChanged: (days) => setState(() {
                  _chosenDays = days;
                  _dirty = true;
                }),
              ),
              if (_keptThisWeek case final kept when kept.isNotEmpty)
                Text(
                  '${l.daysKept}: ${kept.map(fmt.weekday).join(', ')}',
                  style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                ),
              const SizedBox(height: 12),
              _OptionsHeader(
                key: const Key('routine.options'),
                open: _optionsOpen,
                routine: _draft,
                onTap: () => setState(() => _optionsOpen = !_optionsOpen),
              ),
              _Unfold(
                open: _optionsOpen,
                children: [
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _SettingBlock(
                        label: l.restBetweenSets,
                        info: l.restBetweenSetsInfo,
                        child: ValueStepper(
                          key: const Key('routine.setRest'),
                          value: Fmt.duration(_draft.restBetweenSets),
                          semanticLabel: l.restBetweenSets,
                          width: 56,
                          onMinus: _draft.restBetweenSets.inSeconds <= 0
                              ? null
                              : () => _change(
                                  _draft.copyWith(restBetweenSets: _nextRest(_draft.restBetweenSets, -1)),
                                ),
                          onPlus: _draft.restBetweenSets.inMinutes >= 10
                              ? null
                              : () => _change(
                                  _draft.copyWith(restBetweenSets: _nextRest(_draft.restBetweenSets, 1)),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SettingBlock(
                        label: l.restBetweenExercises,
                        info: l.restBetweenExercisesInfo,
                        child: ValueStepper(
                          value: Fmt.duration(_draft.restBetweenExercises),
                          semanticLabel: l.restBetweenExercises,
                          width: 56,
                          onMinus: _draft.restBetweenExercises.inSeconds <= 0
                              ? null
                              : () => _change(
                                  _draft.copyWith(
                                    restBetweenExercises: _nextRest(_draft.restBetweenExercises, -1),
                                  ),
                                ),
                          onPlus: _draft.restBetweenExercises.inMinutes >= 10
                              ? null
                              : () => _change(
                                  _draft.copyWith(
                                    restBetweenExercises: _nextRest(_draft.restBetweenExercises, 1),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _SettingBlock(
                        label: l.readyBeforeEach,
                        info: l.readyInfo,
                        child: ValueStepper(
                          value: _draft.readyCountdown == Duration.zero ? l.off : Fmt.duration(_draft.readyCountdown),
                          semanticLabel: l.readyBeforeEachLong,
                          width: 56,
                          onMinus: _draft.readyCountdown.inSeconds <= 0
                              ? null
                              : () => _change(
                                  _draft.copyWith(readyCountdown: _draft.readyCountdown - const Duration(seconds: 1)),
                                ),
                          onPlus: _draft.readyCountdown.inSeconds >= 10
                              ? null
                              : () => _change(
                                  _draft.copyWith(readyCountdown: _draft.readyCountdown + const Duration(seconds: 1)),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SettingBlock(
                        label: l.rounds,
                        info: l.roundsInfo,
                        child: ValueStepper(
                          key: const Key('routine.rounds'),
                          value: '${_draft.rounds}',
                          semanticLabel: l.rounds,
                          width: 56,
                          onMinus: _draft.rounds <= 1 ? null : () => _change(_draft.copyWith(rounds: _draft.rounds - 1)),
                          onPlus: _draft.rounds >= Routine.maxRounds
                              ? null
                              : () => _change(_draft.copyWith(rounds: _draft.rounds + 1)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // One switch: a warm-up always starts before the day's first
                // workout, so it needn't be added to every day by hand.
                SwitchListTile(
                  key: const Key('routine.warmUp'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l.warmUpRoutine),
                  subtitle: Text(l.prependWarmUpHint),
                  value: _draft.isWarmUp && _draft.prependToEveryWorkout,
                  onChanged: (v) => _change(_draft.copyWith(isWarmUp: v, prependToEveryWorkout: v)),
                ),
                if (_draft.isWarmUp && _draft.prependToEveryWorkout)
                  SwitchListTile(
                    key: const Key('routine.continueAfterWarmUp'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.continueAfterWarmUp),
                    subtitle: Text(l.continueAfterWarmUpHint),
                    value: _draft.continueAfterWarmUp,
                    onChanged: (v) => _change(_draft.copyWith(continueAfterWarmUp: v)),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Not in the first-run guide, which has its own path.
              if (!GuideScope.running(context))
                if (exercises.indexWhere((e) => e.asksForSides) case final i when i >= 0) ...[
                  AskSidesCard(
                    name: context.exerciseName(exercises[i].exerciseId, exercises[i].name),
                    sets: fmt.sets(
                      exercises[i].copyWith(sideMode: SideMode.oneAtATime, sides: () => SideChoice.both),
                      widget.units,
                    ),
                    onAnswer: (mode) => _change(_draft.copyWith(exercises: [
                      // The same exercise is asked about once.
                      for (final e in exercises)
                        e.asksForSides && e.exerciseId == exercises[i].exerciseId ? e.copyWith(sideMode: mode) : e,
                    ])),
                  ),
                  const SizedBox(height: 20),
                ],
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 12,
                runSpacing: 2,
                children: [
                  SectionLabel(l.exercisesHeader(exercises.length)),
                  if (exercises.length > 1 || tellSwipe && exercises.isNotEmpty)
                    Text(
                      [if (exercises.length > 1) l.dragToReorder, if (tellSwipe) l.swipeToDelete].join(' · '),
                      style: TextStyle(fontSize: 12, color: StillsetColors.textTertiary),
                    ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
          itemCount: exercises.length,
          itemBuilder: (context, i) {
            final e = exercises[i];
            final (first, last) = groups[i];
            final inSuperset = last > first;
            Widget card = SurfaceCard(
              padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
              onTap: () => _configure(i),
              child: Row(
                children: [
                  // Opens the exercise; the rest of the row changes its sets,
                  // which is what the first-run guide waits for.
                  GuideDetour(
                    child: ExerciseThumbnail(
                      key: Key('routine.view.$i'),
                      exercise: AppScope.of(context).exerciseById(e.exerciseId),
                      size: 56,
                      onTap: () => _view(i),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.exerciseName(e.exerciseId, e.name),
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          [
                            fmt.sets(e, widget.units),
                            // "3 × 10 per lato" already says enough.
                            if (!e.isOneAtATime && !e.isAlternating)
                              e.kind == ExerciseKind.reps ? l.kindRepsShort : l.kindTimeShort,
                            if (e.sets.length > 1 && e.restBetweenSets != null)
                              l.restBetweenSetsShort(Fmt.duration(e.restBetweenSets!)),
                          ].join(' · '),
                          style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  // Links this exercise to the next one: tap to make or
                  // split a superset.
                  if (i < exercises.length - 1)
                    _LinkButton(
                      key: Key('routine.link.$i'),
                      linked: e.linkedToNext,
                      label: l.linkToNext,
                      onTap: () => _toggleLink(i),
                    ),
                  ReorderableDragStartListener(
                    index: i,
                    child: Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(Icons.drag_indicator_rounded, color: StillsetColors.textTertiary),
                    ),
                  ),
                ],
              ),
            );
            if (i == 0) card = GuideHalo(step: GuideStep.exerciseRow, lights: !typing, child: card);
            // A superset: a lime bar beside its exercises, its name above.
            if (inSuperset) {
              card = IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 4,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(color: StillsetColors.work, borderRadius: BorderRadius.circular(2)),
                    ),
                    Expanded(child: card),
                  ],
                ),
              );
            }
            final deleteBackground = SwipeBackground(
              alignment: Alignment.centerRight,
              color: StillsetColors.danger,
              icon: Icons.delete_outline_rounded,
              label: l.delete,
            );
            final swipeable = Dismissible(
              key: ValueKey('swipe-${_rowIds[i]}'),
              confirmDismiss: (direction) async {
                if (direction == DismissDirection.startToEnd) {
                  _duplicateExercise(i);
                  return false;
                }
                return true;
              },
              onDismissed: (_) {
                _removeExercise(i);
                AppScope.of(context).markSwipeLearned(SwipeRow.exercises);
              },
              background: SwipeBackground(
                alignment: Alignment.centerLeft,
                color: StillsetColors.work,
                icon: Icons.copy_rounded,
                label: l.duplicate,
              ),
              secondaryBackground: deleteBackground,
              child: card,
            );
            return Padding(
              key: ValueKey('row-${_rowIds[i]}'),
              padding: EdgeInsets.only(bottom: inSuperset && i < last ? 6 : 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (inSuperset && i == first)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(Icons.link_rounded, size: 16, color: StillsetColors.work),
                          const SizedBox(width: 6),
                          Text(
                            l.superset.toUpperCase(),
                            style: StillsetFonts.label().copyWith(color: StillsetColors.work),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l.supersetHint,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: StillsetColors.textTertiary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Around the slide too: the bin it uncovers is in the light.
                  GuideSpot(
                    on: rowLit(i),
                    child: SwipePeek(
                      row: SwipeRow.exercises,
                      enabled: i == 0 && !_peeked && (guideStep == null || rowLit(i)),
                      onShown: () => _peeked = true,
                      background: deleteBackground,
                      child: swipeable,
                    ),
                  ),
                ],
              ),
            );
          },
          footer: GuideHalo(
            step: GuideStep.addExercise,
            lights: !typing && !unnamed,
            child: OutlinedButton.icon(
            key: const Key('routine.addExercise'),
            onPressed: _addExercises,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              side: BorderSide(color: StillsetColors.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            icon: const Icon(Icons.add_rounded),
            label: Text(l.addExercise),
          ),
          ),
        ),
      ),
    );
  }
}

Duration _nextRest(Duration rest, int direction) =>
    nextTimeSetting(rest, direction, small: const Duration(seconds: 15));

/// Opens and closes the options of the routine. While they are closed it
/// says what they are set to.
class _OptionsHeader extends StatelessWidget {
  const _OptionsHeader({super.key, required this.open, required this.routine, required this.onTap});

  final bool open;
  final Routine routine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final r = routine;
    return Semantics(
      button: true,
      expanded: open,
      child: SurfaceCard(
        onTap: onTap,
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.routineOptions, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  if (!open) ...[
                    const SizedBox(height: 4),
                    Text(
                      [
                        l.optionsRests(Fmt.duration(r.restBetweenSets), Fmt.duration(r.restBetweenExercises)),
                        l.optionsReady(Fmt.duration(r.readyCountdown)),
                        l.roundCount(r.rounds),
                      ].join(' · '),
                      style: TextStyle(fontSize: 13, height: 1.35, color: StillsetColors.textSecondary),
                    ),
                    if (r.isWarmUp && r.prependToEveryWorkout) ...[
                      const SizedBox(height: 4),
                      Text(
                        [l.optionsWarmUp, if (r.continueAfterWarmUp) l.optionsWarmUpGoesOn].join(', '),
                        style: TextStyle(fontSize: 13, height: 1.35, color: StillsetColors.work),
                      ),
                    ],
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedRotation(
              turns: open ? 0.5 : 0,
              duration: _unfoldTime(context),
              child: Icon(Icons.expand_more_rounded, color: StillsetColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

Duration _unfoldTime(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 200);

/// [children] in a column, that opens downwards.
class _Unfold extends StatefulWidget {
  const _Unfold({required this.open, required this.children});

  final bool open;
  final List<Widget> children;

  @override
  State<_Unfold> createState() => _UnfoldState();
}

class _UnfoldState extends State<_Unfold> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, value: widget.open ? 1 : 0)
    ..addStatusListener((s) {
      if (s == AnimationStatus.dismissed) setState(() {});
    });
  late final _size = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void didUpdateWidget(_Unfold old) {
    super.didUpdateWidget(old);
    if (old.open == widget.open) return;
    _c.duration = _unfoldTime(context);
    widget.open ? _c.forward() : _c.reverse();
  }

  @override
  void dispose() {
    _size.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.open && _c.isDismissed) return const SizedBox(width: double.infinity);
    return SizeTransition(
      sizeFactor: _size,
      alignment: Alignment.topCenter,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: widget.children),
    );
  }
}

/// One value of the routine. Its name, with the "i" beside it, tells what it is.
class _SettingBlock extends StatelessWidget {
  const _SettingBlock({required this.label, required this.info, required this.child});

  final String label;
  final String info;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Semantics(
            button: true,
            label: context.l10n.whatIsIt(label),
            excludeSemantics: true,
            onTap: () => showInfo(context, title: label, text: info),
            child: InkWell(
              onTap: () => showInfo(context, title: label, text: info),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44, minWidth: double.infinity),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(28, 12, 28, 8),
                      child: WholeWords(label.toUpperCase(), textAlign: TextAlign.center, style: StillsetFonts.label()),
                    ),
                    Positioned(
                      top: 9,
                      right: 9,
                      child: Icon(Icons.info_outline_rounded, size: 18, color: StillsetColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(padding: const EdgeInsets.fromLTRB(12, 0, 12, 10), child: FittedBox(child: child)),
        ],
      ),
    );
  }
}

/// The chain on an exercise of the list: lime when it makes a superset
/// with the next one.
class _LinkButton extends StatelessWidget {
  const _LinkButton({super.key, required this.linked, required this.label, required this.onTap});

  final bool linked;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 40,
        child: IconButton(
          tooltip: label,
          isSelected: linked,
          onPressed: onTap,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 40, height: 40),
          style: IconButton.styleFrom(
            backgroundColor: linked ? StillsetColors.work.withValues(alpha: 0.15) : Colors.transparent,
          ),
          icon: Icon(
            linked ? Icons.link_rounded : Icons.link_off_rounded,
            size: 18,
            color: linked ? StillsetColors.work : StillsetColors.textTertiary,
          ),
        ),
      );
}
