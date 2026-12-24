import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/exercise_photo.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/format.dart';
import 'exercise_detail_screen.dart';
import 'exercise_sheet.dart';

/// Search the catalog and the person's own exercises, tick one or more, and
/// add them in the order they were ticked. Pops with the chosen exercises.
class ExercisePickerScreen extends StatefulWidget {
  const ExercisePickerScreen({super.key});

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  final _query = TextEditingController();
  MuscleGroup? _group;

  /// Only the person's own exercises.
  bool _own = false;

  /// The equipment to show, by catalog name or as typed; empty shows all.
  final _equipment = <String>{};
  final _picked = <Exercise>[];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _toggle(Exercise e) => setState(() {
        final i = _picked.indexWhere((p) => p.id == e.id);
        i >= 0 ? _picked.removeAt(i) : _picked.add(e);
      });

  Future<void> _create() async {
    final result = await showExerciseSheet(context, name: _query.text.trim());
    if (result != null) setState(() => _picked.add(result.exercise));
  }

  Future<void> _edit(Exercise e) async {
    final result = await showExerciseSheet(context, exercise: e);
    if (result == null) return;
    setState(() {
      final i = _picked.indexWhere((p) => p.id == e.id);
      if (i >= 0) result.deleted ? _picked.removeAt(i) : _picked[i] = result.exercise;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final hasOwn = state.customExercises.isNotEmpty;
    final own = _own && hasOwn;
    final knownEquipment = [for (final q in Equipment.values) q.catalogName, ...state.ownEquipment];
    // A typed one may be gone, with the exercise that had it.
    final equipment = _equipment.intersection(knownEquipment.toSet());
    final results = [
      for (final e in state.allExercises
          .search(_query.text, group: _group, languageCode: Localizations.localeOf(context).languageCode))
        if ((!own || e.custom) && (equipment.isEmpty || e.equipment.any(equipment.contains))) e,
    ];
    final query = _query.text.trim();
    final n = _picked.length;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: Text(l.addExercises, style: StillsetFonts.heading(20)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              key: const Key('picker.search'),
              controller: _query,
              autofocus: false,
              decoration: InputDecoration(
                hintText: l.searchExercise,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _chip(l.all, selected: !own && _group == null, onSelected: () {
                  _own = false;
                  _group = null;
                }),
                if (hasOwn)
                  _chip(l.yourExercises, selected: own, onSelected: () {
                    _own = true;
                    _group = null;
                  }),
                for (final g in MuscleGroup.values)
                  _chip(fmt.group(g), selected: _group == g, onSelected: () {
                    _own = false;
                    _group = g;
                  }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView(
              key: const Key('picker.equipment'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                for (final q in knownEquipment)
                  _chip(
                    fmt.equipment(q),
                    selected: equipment.contains(q),
                    onSelected: () => _equipment.remove(q) || _equipment.add(q),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (own)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                l.swipeOwnHint,
                style: const TextStyle(fontSize: 12, color: StillsetColors.textTertiary),
              ),
            ),
          if (results.isEmpty && (own || _group != null || equipment.isNotEmpty))
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Text(l.noExercisesFound, style: const TextStyle(color: StillsetColors.textSecondary)),
            ),
          Expanded(
            child: ListView.builder(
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
                          const CircleAvatar(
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
            ),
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
          // Done searching: the guide goes on to the button at the bottom.
          if (GuideScope.running(context)) FocusManager.instance.primaryFocus?.unfocus();
          _toggle(e);
        },
        child: Row(
          children: [
            // The picture opens the exercise, the rest of the row picks it.
            // During the first-run guide the whole row picks.
            ExerciseThumbnail(
              key: Key('picker.view.${e.id}'),
              exercise: e,
              size: 64,
              onTap: GuideScope.running(context) ? null : () => _view(e),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _texts(
                e.nameFor(Localizations.localeOf(context).languageCode),
                [fmt.exerciseSubtitle(e), if (e.custom) l.yours].where((s) => s.isNotEmpty).join(' · '),
              ),
            ),
            const SizedBox(width: 12),
            CircleAvatar(
              radius: 14,
              backgroundColor: picked ? GuideScope.chosen(context) : StillsetColors.surfaceRaised,
              child: picked
                  ? Text(
                      '${order + 1}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: StillsetColors.background,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : const Icon(Icons.add_rounded, size: 18, color: StillsetColors.textSecondary),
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
          picked: _picked.any((p) => p.id == e.id),
        ),
      ),
    );
    if (mounted && toggle == true) _toggle(e);
  }

  Widget _texts(String title, String subtitle) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
        ],
      );

  Widget _chip(String label, {required bool selected, required VoidCallback onSelected}) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(
            label,
            style: TextStyle(
              color: selected ? StillsetColors.background : StillsetColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          selected: selected,
          selectedColor: GuideScope.chosen(context),
          side: selected ? BorderSide(color: GuideScope.chosen(context)) : null,
          showCheckmark: false,
          onSelected: (_) => setState(onSelected),
        ),
      );
}
