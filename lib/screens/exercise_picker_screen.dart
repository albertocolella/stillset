import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/common_exercises.dart';
import '../models/exercise.dart';
import '../models/muscle_parts.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/exercise_filters.dart';
import '../widgets/exercise_photo.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/guide_veil.dart';
import '../widgets/format.dart';
import 'exercise_detail_screen.dart';
import 'exercise_sheet.dart';
import '../widgets/whole_words.dart';

/// Search the catalog and the person's own exercises, tick one or more, and
/// add them in the order they were ticked. Pops with the chosen exercises.
///
/// With [single] the first one tapped is the choice.
///
/// [ExercisePickerScreen.browsing] is the Esercizi tab: nothing to choose,
/// a tap opens the exercise.
class ExercisePickerScreen extends StatefulWidget {
  const ExercisePickerScreen({super.key, this.single = false}) : browsing = false;

  const ExercisePickerScreen.browsing({super.key})
      : single = false,
        browsing = true;

  final bool single;
  final bool browsing;

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  final _query = TextEditingController();

  /// The types to show; empty shows all. Null stands for the person's own
  /// exercises, whatever their type.
  Set<ExerciseType?> _types = {};

  /// The muscles to show, as [MuscleGroup]s and the [MusclePart]s that narrow
  /// them; empty shows all.
  Set<Enum> _muscles = {};

  /// The equipment to show, by catalog name or as typed; empty shows all.
  Set<String> _equipment = {};
  final _picked = <Exercise>[];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _toggle(Exercise e) {
    if (widget.single) return Navigator.of(context).pop([e]);
    setState(() {
      final i = _picked.indexWhere((p) => p.id == e.id);
      i >= 0 ? _picked.removeAt(i) : _picked.add(e);
    });
  }

  Future<void> _create() async {
    final result = await showExerciseSheet(context, name: _query.text.trim());
    if (result == null || !mounted) return;
    // In the tab it stays in sight, found by its name.
    widget.browsing ? setState(() => _query.text = result.exercise.name) : _toggle(result.exercise);
  }

  Future<void> _edit(Exercise e) async {
    final result = await showExerciseSheet(context, exercise: e);
    if (result == null) return;
    setState(() {
      final i = _picked.indexWhere((p) => p.id == e.id);
      if (i >= 0) result.deleted ? _picked.removeAt(i) : _picked[i] = result.exercise;
    });
  }

  /// What the search and the filters leave.
  List<Exercise> _results() {
    final state = AppScope.of(context);
    final types = _typesIn(state);
    final equipment = _equipmentIn(state);
    final yours = state.usedExercises(DateTime.now());
    return [
      for (final e in state.allExercises.search(
        _query.text,
        languageCode: Localizations.localeOf(context).languageCode,
        place: state.exerciseOrder == ExerciseOrder.common ? (e) => commonPlace(e, yours) : null,
      ))
        if ((types.isEmpty || e.types.any(types.contains) || e.custom && types.contains(null)) &&
            (_muscles.isEmpty || matchesMuscles(e, _muscles)) &&
            (equipment.isEmpty || e.equipment.any(equipment.contains)))
          e,
    ];
  }

  /// The chosen types; the person's own exercises may be gone.
  Set<ExerciseType?> _typesIn(AppState state) =>
      state.customExercises.isEmpty ? _types.difference({null}) : _types;

  Map<ExerciseType?, String> _typeNames(AppState state) => {
        for (final t in ExerciseType.values) t: Fmt.of(context).type(t),
        if (state.customExercises.isNotEmpty) null: context.l10n.yourExercises,
      };

  static List<String> _knownEquipment(AppState state) =>
      [for (final q in Equipment.values) q.catalogName, ...state.ownEquipment];

  /// The chosen equipment; a typed one may be gone, with the exercise that
  /// had it.
  Set<String> _equipmentIn(AppState state) => _equipment.intersection(_knownEquipment(state).toSet());

  void _filterTypes() {
    FocusManager.instance.primaryFocus?.unfocus();
    final state = AppScope.of(context);
    showFilterSheet<ExerciseType?>(
      context,
      title: context.l10n.filterType,
      options: _typeNames(state),
      chosen: _typesIn(state),
      count: () => _results().length,
      onChanged: (chosen) => setState(() => _types = chosen),
    );
  }

  void _filterMuscles() {
    FocusManager.instance.primaryFocus?.unfocus();
    final fmt = Fmt.of(context);
    showFilterSheet<Enum>(
      context,
      title: context.l10n.filterMuscle,
      options: {for (final g in MuscleGroup.values) g: fmt.group(g)},
      parts: {
        for (final g in MuscleGroup.values)
          g: {for (final p in MusclePart.of(g)) p: (label: fmt.musclePart(p), hint: fmt.musclePartHint(p))},
      },
      chosen: _muscles,
      count: () => _results().length,
      onChanged: (chosen) => setState(() => _muscles = chosen),
    );
  }

  void _filterEquipment() {
    FocusManager.instance.primaryFocus?.unfocus();
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    showFilterSheet<String>(
      context,
      title: context.l10n.filterEquipment,
      options: {for (final q in _knownEquipment(state)) q: fmt.equipment(q)},
      chosen: _equipmentIn(state),
      outline: Equipment.fromCatalog,
      count: () => _results().length,
      onChanged: (chosen) => setState(() => _equipment = chosen),
    );
  }

  @override
  Widget build(BuildContext context) =>
      widget.browsing ? _body(context) : GuideVeil(active: GuideScope.running(context), child: _screen(context));

  Widget _screen(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.single ? l.chooseExercise : l.addExercises, style: StillsetFonts.heading(20))),
      ),
      body: _body(context),
    );
  }

  Widget _body(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final types = _typesIn(state);
    final own = types.length == 1 && types.single == null;
    final equipment = _equipmentIn(state);
    final results = _results();
    final total = state.allExercises.all.length;
    final nothing = results.isEmpty && (types.isNotEmpty || _muscles.isNotEmpty || equipment.isNotEmpty);
    final query = _query.text.trim();
    final n = _picked.length;
    // The guide leaves the search and the list in the light also once
    // something is picked: a routine has more than one exercise.
    final choosing = GuideScope.maybeOf(context)?.step == GuideStep.pickExercises;
    return Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, widget.browsing ? 14 : 4, 20, 10),
            child: GuideSpot(on: choosing, child: TextField(
              key: const Key('picker.search'),
              controller: _query,
              autofocus: false,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l.searchExercise,
                prefixIcon: const Icon(Icons.search_rounded),
                // The keyboard stays as it is, and so do the filters.
                suffixIcon: _query.text.isEmpty
                    ? null
                    : IconButton(
                        key: const Key('picker.clearSearch'),
                        tooltip: l.clearSearch,
                        onPressed: () => setState(_query.clear),
                        icon: Icon(Icons.close_rounded, color: StillsetColors.textSecondary),
                      ),
              ),
              onChanged: (_) => setState(() {}),
            )),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FilterRow([
              FilterButton(
                key: const Key('picker.type'),
                name: l.filterType,
                chosen: [
                  for (final MapEntry(:key, :value) in _typeNames(state).entries)
                    if (types.contains(key)) value,
                ],
                onTap: _filterTypes,
              ),
              FilterButton(
                key: const Key('picker.muscle'),
                name: l.filterMuscle,
                chosen: [
                  for (final g in MuscleGroup.values)
                    if (_muscles.contains(g))
                      if (MusclePart.of(g).where(_muscles.contains) case final parts when parts.isNotEmpty)
                        for (final p in parts) fmt.musclePart(p)
                      else
                        fmt.group(g),
                ],
                onTap: _filterMuscles,
              ),
              FilterButton(
                key: const Key('picker.equipment'),
                name: l.filterEquipment,
                chosen: [
                  for (final q in _knownEquipment(state))
                    if (equipment.contains(q)) fmt.equipment(q),
                ],
                onTap: _filterEquipment,
              ),
            ]),
          ),
          // How many there are, how many the search and the filters leave, and
          // in which order.
          if (nothing)
            const SizedBox(height: 8)
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 12, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      results.length == total ? l.exerciseCount(total) : l.exerciseCountOf(results.length, total),
                      key: const Key('picker.count'),
                      style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                    ),
                  ),
                  const SizedBox(width: 12),
                  _order(state),
                ],
              ),
            ),
          if (own)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l.swipeOwnHint,
                style: TextStyle(fontSize: 12, color: StillsetColors.textTertiary),
              ),
            ),
          if (nothing)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Text(l.noExercisesFound, style: TextStyle(color: StillsetColors.textSecondary)),
            ),
          Expanded(
            child: GuideSpot(on: choosing, radius: 0, child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              itemCount: results.length + (query.isEmpty ? 0 : 1),
              itemBuilder: (context, i) {
                if (i == results.length) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SurfaceCard(
                      key: const Key('picker.create'),
                      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                      onTap: _create,
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: StillsetColors.surfaceRaised,
                            child: Icon(Icons.add_rounded, color: StillsetColors.work),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: _texts(l.createNamed(query), l.createHint)),
                        ],
                      ),
                    ),
                  );
                }
                final e = results[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _row(e, fmt),
                );
              },
            )),
          ),
          if (n > 0)
            BottomAction(
              child: GuideHalo(
                step: GuideStep.pickExercises,
                radius: 30,
                child: GradientButton(
                  label: l.addNExercises(n),
                  onPressed: () => Navigator.of(context).pop(List<Exercise>.of(_picked)),
                ),
              ),
            ),
        ],
      );
  }

  /// The order of the list, and the menu to change it.
  Widget _order(AppState state) {
    final l = context.l10n;
    final names = {ExerciseOrder.common: l.orderCommon, ExerciseOrder.name: l.orderName};
    return PopupMenuButton<ExerciseOrder>(
      key: const Key('picker.order'),
      tooltip: l.orderTooltip,
      initialValue: state.exerciseOrder,
      onSelected: state.saveExerciseOrder,
      itemBuilder: (_) => [
        for (final MapEntry(:key, :value) in names.entries)
          PopupMenuItem(
            key: Key('picker.order.${key.name}'),
            value: key,
            child: Text(
              value,
              style: key == state.exerciseOrder ? TextStyle(fontWeight: FontWeight.w600, color: StillsetColors.work) : null,
            ),
          ),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              names[state.exerciseOrder]!,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: StillsetColors.textPrimary),
            ),
            Icon(Icons.expand_more_rounded, size: 18, color: StillsetColors.textSecondary),
          ],
        ),
      ),
    );
  }

  /// An exercise as a card, like in the routine; the person's
  /// own are swiped right to change them and
  /// left to delete them.
  Widget _row(Exercise e, Fmt fmt) {
    final l = context.l10n;
    final order = _picked.indexWhere((p) => p.id == e.id);
    final picked = order >= 0;
    final card = Semantics(
      selected: picked,
      child: SurfaceCard(
        key: Key('picker.row.${e.id}'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        borderColor: picked && !GuideScope.running(context) ? StillsetColors.work : null,
        onTap: () {
          if (widget.browsing) return unawaited(_view(e));
          // Done searching: the guide goes on to the button at the bottom.
          if (GuideScope.running(context)) FocusManager.instance.primaryFocus?.unfocus();
          _toggle(e);
        },
        child: Row(
          children: [
            // The picture opens the exercise, the rest of the row picks it.
            ExerciseThumbnail(
              key: Key('picker.view.${e.id}'),
              exercise: e,
              size: 64,
              onTap: widget.browsing ? null : () => _view(e),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _texts(
                e.nameFor(Localizations.localeOf(context).languageCode),
                [fmt.exerciseSubtitle(e), if (e.custom) l.yours].where((s) => s.isNotEmpty).join(' · '),
              ),
            ),
            if (!widget.browsing) const SizedBox(width: 12),
            if (!widget.browsing) CircleAvatar(
              radius: 14,
              backgroundColor: picked ? GuideScope.chosen(context) : StillsetColors.surfaceRaised,
              child: picked
                  ? Text(
                      '${order + 1}',
                      style: TextStyle(
                        fontSize: 13,
                        color: StillsetColors.background,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : Icon(
                      widget.single ? Icons.swap_horiz_rounded : Icons.add_rounded,
                      size: 18,
                      color: StillsetColors.textSecondary,
                    ),
            ),
          ],
        ),
      ),
    );
    if (!e.custom) return card;
    return Dismissible(
      key: ValueKey('own-${e.id}'),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) return confirmDeleteExercise(context, e);
        unawaited(_edit(e));
        return false;
      },
      onDismissed: (_) {
        setState(() => _picked.removeWhere((p) => p.id == e.id));
        AppScope.of(context).deleteCustomExercise(e);
      },
      background: SwipeBackground(
        alignment: Alignment.centerLeft,
        color: StillsetColors.work,
        icon: Icons.edit_outlined,
        label: l.edit,
      ),
      secondaryBackground: SwipeBackground(
        alignment: Alignment.centerRight,
        color: StillsetColors.danger,
        icon: Icons.delete_outline_rounded,
        label: l.delete,
      ),
      child: card,
    );
  }

  Future<void> _view(Exercise e) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final toggle = await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => ExerciseDetailScreen.choosing(
          catalogEntry: e,
          picked: widget.browsing ? null : _picked.any((p) => p.id == e.id),
          single: widget.single,
        ),
      ),
    );
    if (mounted && toggle == true) _toggle(e);
  }

  Widget _texts(String title, String subtitle) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          WholeWords(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(subtitle, style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
        ],
      );
}
