import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/exercise_drawing.dart';
import '../widgets/exercise_photo.dart';
import '../widgets/exercise_placeholder.dart';
import '../widgets/exercise_steps.dart';
import '../widgets/format.dart';
import '../widgets/muscle_section.dart';
import '../widgets/note_sheet.dart';
import 'alternatives_sheet.dart';

/// The exercise image and notes at full size. The workout stays paused while
/// it is open.
///
/// [ExerciseDetailScreen.choosing] is the same screen for an exercise of the
/// list: also the notes from the routines that have it, and a
/// button that adds it, or takes it away again. It pops with true when that
/// is tapped. With [single] the button chooses it, and nothing else.
class ExerciseDetailScreen extends StatefulWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
    required this.catalogEntry,
    required this.header,
    this.onNote,
    this.onSwap,
    this.original,
  })  : picked = null,
        single = false;

  const ExerciseDetailScreen.choosing({super.key, required Exercise this.catalogEntry, required bool this.picked, this.single = false})
      : exercise = null,
        onNote = null,
        onSwap = null,
        original = null,
        header = '';

  final RoutineExercise? exercise;
  final Exercise? catalogEntry;
  final String header;

  /// Whether it is already chosen in the list; null in the workout.
  final bool? picked;

  /// Saves the note written here, null when it was taken away. Without it the
  /// note can only be read.
  final ValueChanged<String?>? onNote;

  /// Puts another exercise in its place; then the screen closes. Without it
  /// the alternatives are not offered.
  final ValueChanged<Exercise>? onSwap;

  /// The one of the routine, when [exercise] is there in its place.
  final RoutineExercise? original;

  final bool single;

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  late String? _note = widget.exercise?.note;
  final _muscles = GlobalKey();

  void _showMuscles() {
    final section = _muscles.currentContext;
    if (section == null) return;
    Scrollable.ensureVisible(
      section,
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
  }

  Future<void> _swap() async {
    final other = await showAlternatives(context, exercise: widget.exercise!, original: widget.original);
    if (other == null || !mounted) return;
    widget.onSwap!(other);
    Navigator.of(context).pop();
  }

  Future<void> _editNote() async {
    final text = await showNoteSheet(context, note: _note);
    if (text == null || !mounted) return;
    final note = text.isEmpty ? null : text;
    if (note == _note) return;
    setState(() => _note = note);
    widget.onNote!(note);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final exercise = widget.exercise;
    final catalogEntry = widget.catalogEntry;
    final picked = widget.picked;
    final canWrite = widget.onNote != null;
    final id = exercise?.exerciseId ?? catalogEntry!.id;
    // From the list: what was noted in the routines that already have it.
    final notes = [
      if (exercise != null) ...[
        if ((_note ?? '').isNotEmpty) (routine: null, text: _note!),
      ] else
        for (final r in AppScope.of(context).routines)
          for (final e in r.exercises)
            if (e.exerciseId == id && (e.note ?? '').isNotEmpty) (routine: r.name, text: e.note!),
    ];
    String list(Iterable<String> names) =>
        [for (final (i, n) in names.indexed) i == 0 ? n : fmt.midSentence(n)].join(', ');
    // In the order of the filter.
    final types = [
      if (catalogEntry != null)
        for (final t in ExerciseType.values)
          if (catalogEntry.types.contains(t)) fmt.type(t),
    ];
    final equipment = [
      for (final (i, q) in (catalogEntry?.equipment ?? const <String>[]).where((q) => q != 'other').indexed)
        i == 0 ? fmt.equipment(q) : fmt.equipmentMidSentence(q),
    ];
    // Only the main ones: MuscleSection has them all.
    final muscles = [for (final m in catalogEntry?.primaryMuscles ?? const <Muscle>[]) fmt.muscle(m)];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: Text(widget.header, style: StillsetFonts.label()),
        centerTitle: true,
        leading: IconButton(
          tooltip: l.close,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      // Not a lazy list: the tap on the small figure looks for the muscles, further down.
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: StillsetColors.surface,
                  border: Border.all(color: StillsetColors.border),
                  borderRadius: BorderRadius.circular(24),
                ),
                alignment: Alignment.center,
                clipBehavior: Clip.antiAlias,
                child: ExercisePhoto(
                  exercise: catalogEntry,
                  placeholder: ExerciseDrawing(
                    exerciseId: id,
                    sex: AppScope.maybeOf(context)?.profile?.drawings,
                    bodyMap: catalogEntry,
                    onBodyMapTap: _showMuscles,
                    placeholder: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Expanded(child: ExercisePlaceholder(exercise: catalogEntry)),
                          // Own exercises get a picture only if the person adds one.
                          if (catalogEntry?.custom != true)
                            Text(l.imageComing, style: const TextStyle(color: StillsetColors.textTertiary)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(context.exerciseName(id, exercise?.name ?? catalogEntry!.name), style: StillsetFonts.heading(28)),
            if (muscles.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(list(muscles), style: const TextStyle(color: StillsetColors.textSecondary)),
            ],
            if (types.isNotEmpty || equipment.isNotEmpty) const SizedBox(height: 12),
            if (types.isNotEmpty) _Fact(l.filterType, list(types)),
            if (equipment.isNotEmpty) _Fact(l.filterEquipment, equipment.join(', ')),
            if (widget.onSwap != null) ...[
              const SizedBox(height: 16),
              AlternativesButton(key: const Key('detail.swap'), label: l.alternatives, onPressed: _swap),
            ],
            for (final note in notes) ...[
              const SizedBox(height: 24),
              InkWell(
                key: canWrite ? const Key('detail.note') : null,
                onTap: canWrite ? _editNote : null,
                borderRadius: BorderRadius.circular(8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionLabel(note.routine == null ? l.yourNotes : '${l.yourNotes} · ${note.routine}'),
                          const SizedBox(height: 8),
                          Text(
                            note.text,
                            style: const TextStyle(fontSize: 16, height: 1.5, color: Color(0xFFD4D4D8)),
                          ),
                        ],
                      ),
                    ),
                    if (canWrite) ...[
                      const SizedBox(width: 12),
                      Icon(Icons.edit_outlined, size: 20, color: StillsetColors.textSecondary, semanticLabel: l.edit),
                    ],
                  ],
                ),
              ),
            ],
            if (canWrite && notes.isEmpty) ...[
              const SizedBox(height: 12),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('detail.addNote'),
                  onPressed: _editNote,
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(l.addNote),
                ),
              ),
            ],
            ExerciseSteps(exerciseId: id),
            if (catalogEntry != null)
              MuscleSection(
                key: _muscles,
                exercise: catalogEntry,
                sex: AppScope.maybeOf(context)?.profile?.drawings,
              ),
          ],
        ),
      ),
      bottomNavigationBar: picked == null
          ? null
          : BottomAction(
              child: picked
                  ? OutlinedButton(
                      key: const Key('detail.toggle'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: Text(l.removeExercise),
                    )
                  : GradientButton(
                      key: const Key('detail.toggle'),
                      label: widget.single ? l.chooseThisExercise : l.addExercise,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
            ),
    );
  }
}

/// "Tipo: Cardio", the name fainter than what it says.
class _Fact extends StatelessWidget {
  const _Fact(this.name, this.value);

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text.rich(
          TextSpan(
            text: '$name: ',
            style: const TextStyle(color: StillsetColors.textSecondary),
            children: [TextSpan(text: value, style: const TextStyle(color: StillsetColors.textPrimary))],
          ),
        ),
      );
}
