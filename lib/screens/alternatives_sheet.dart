import 'package:material_ui/material_ui.dart';

import '../data/alternatives.dart';
import '../data/app_state.dart';
import '../models/exercise.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/exercise_photo.dart';
import '../widgets/format.dart';
import '../widgets/whole_words.dart';
import 'exercise_detail_screen.dart';
import 'exercise_picker_screen.dart';

/// What can take the place of [exercise]: a few that work alike, or any other
/// through the search. Null when it is closed without choosing.
///
/// When [exercise] itself is there in the place of [original], the
/// alternatives are the ones to [original], which comes first.
Future<Exercise?> showAlternatives(BuildContext context, {required RoutineExercise exercise, RoutineExercise? original}) =>
    showModalBottomSheet<Exercise>(
      context: context,
      backgroundColor: StillsetColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      // The list takes the drags, so this closes it, and so does a tap above.
      showDragHandle: true,
      constraints: BoxConstraints(maxWidth: 640, maxHeight: MediaQuery.sizeOf(context).height * 0.88),
      builder: (_) => _AlternativesSheet(exercise: exercise, original: original),
    );

class _AlternativesSheet extends StatefulWidget {
  const _AlternativesSheet({required this.exercise, this.original});

  final RoutineExercise exercise;
  final RoutineExercise? original;

  @override
  State<_AlternativesSheet> createState() => _AlternativesSheetState();
}

class _AlternativesSheetState extends State<_AlternativesSheet> {
  RoutineExercise get _origin => widget.original ?? widget.exercise;

  /// The equipment to show, by catalog name; null shows the best of all.
  String? _equipment;

  // Worked out once: the whole catalog is compared each time.
  final Map<String?, List<Exercise>> _found = {};
  late final Set<String> _available = switch (_entry) {
    null => const {},
    final entry => alternativeEquipment(entry, _others),
  };

  late final Exercise? _entry = AppScope.of(context).exerciseById(_origin.exerciseId);
  late final List<Exercise> _others = [
    for (final e in AppScope.of(context).allExercises.all)
      if (e.id != widget.exercise.exerciseId) e,
  ];

  List<Exercise> get _shown => _found[_equipment] ??= switch (_entry) {
        null => const [],
        final entry => alternativesTo(entry, _others, equipment: _equipment),
      };

  Future<void> _search() async {
    final picked = await Navigator.of(context).push<List<Exercise>>(
      MaterialPageRoute(builder: (_) => const ExercisePickerScreen(single: true)),
    );
    if (mounted && picked != null && picked.isNotEmpty) Navigator.pop(context, picked.first);
  }

  Future<void> _view(Exercise e) async {
    final chosen = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen.choosing(catalogEntry: e, picked: false, single: true),
      ),
    );
    if (mounted && chosen == true) Navigator.pop(context, e);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final shown = _shown;
    final original = widget.original == null ? null : _entry;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: ListView(
              key: const Key('alternatives.list'),
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.insteadOf, style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
                      const SizedBox(height: 4),
                      Text(context.exerciseName(_origin.exerciseId, _origin.name), style: StillsetFonts.heading(22)),
                      const SizedBox(height: 6),
                      Text(
                        shown.isEmpty ? l.noAlternatives : l.alternativesHint,
                        style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                if (_available.length > 1) ...[
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 20, right: 12),
                    child: Row(
                      children: [
                        _chip(null, l.all),
                        for (final q in _available) _chip(q, fmt.equipment(q)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                if (original != null) _row(original, fmt, back: true),
                for (final e in shown)
                  if (e.id != original?.id) _row(e, fmt),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: OutlinedButton.icon(
              key: const Key('alternatives.search'),
              onPressed: _search,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                foregroundColor: StillsetColors.textPrimary,
                side: BorderSide(color: StillsetColors.border),
              ),
              icon: const Icon(Icons.search_rounded, size: 20),
              label: Text(l.searchAllExercises, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String? equipment, String label) {
    final on = equipment == _equipment;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Semantics(
        button: true,
        selected: on,
        child: Material(
          color: on ? StillsetColors.work : StillsetColors.surfaceRaised,
          borderRadius: BorderRadius.circular(12),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('alternatives.equipment.${equipment ?? 'all'}'),
            onTap: () => setState(() => _equipment = equipment),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    label,
                    style: StillsetFonts.weight(
                      TextStyle(fontSize: 14, color: on ? StillsetColors.background : StillsetColors.textPrimary),
                      FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The picture opens the exercise, the rest of the row chooses it. [back]
  /// is the routine's own.
  Widget _row(Exercise e, Fmt fmt, {bool back = false}) => InkWell(
        key: Key('alternatives.row.${e.id}'),
        onTap: () => Navigator.pop(context, e),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: Row(
            children: [
              ExerciseThumbnail(
                key: Key('alternatives.view.${e.id}'),
                exercise: e,
                size: 64,
                onTap: () => _view(e),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WholeWords(
                      e.nameFor(Localizations.localeOf(context).languageCode),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      back ? context.l10n.backToRoutineExercise : fmt.exerciseSubtitle(e),
                      style: TextStyle(fontSize: 13, color: back ? StillsetColors.work : StillsetColors.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 18,
                backgroundColor: StillsetColors.surfaceRaised,
                child: Icon(
                  back ? Icons.undo_rounded : Icons.swap_horiz_rounded,
                  size: 20,
                  color: StillsetColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
}

/// Opens [showAlternatives] from the page of an exercise.
class AlternativesButton extends StatelessWidget {
  const AlternativesButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(50),
          backgroundColor: StillsetColors.surfaceRaised,
          foregroundColor: StillsetColors.textPrimary,
          backgroundBuilder: (_, _, child) => child!,
        ),
        icon: const Icon(Icons.swap_horiz_rounded, size: 22),
        label: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 15)),
      );
}
