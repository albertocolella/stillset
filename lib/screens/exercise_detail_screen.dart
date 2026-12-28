import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../models/exercise_tempo.dart';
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
/// is tapped. With [single] the button chooses it, and nothing else; without
/// [picked] there is no button.
class ExerciseDetailScreen extends StatefulWidget {
  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
    required this.catalogEntry,
    required this.header,
    this.goal,
    this.onNote,
    this.onSwap,
    this.original,
  })  : picked = null,
        single = false;

  const ExerciseDetailScreen.choosing({super.key, required Exercise this.catalogEntry, required this.picked, this.single = false})
      : exercise = null,
        onNote = null,
        onSwap = null,
        original = null,
        goal = null,
        header = '';

  final RoutineExercise? exercise;
  final Exercise? catalogEntry;
  final String header;

  /// In the workout, what the set asks for. It stays in the bar, in sight also
  /// further down the page.
  final String? goal;

  /// Whether it is already chosen in the list; null when there is nothing to
  /// choose it for, as in the workout.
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
    // One line, as under the names in the list: "Quads · cardio · kickboard, pool".
    // Of the muscles only the main ones: MuscleSection has them all.
    final facts = [
      if (catalogEntry != null) ...[
        [
          for (final (i, m) in catalogEntry.primaryMuscles.indexed)
            i == 0 ? fmt.muscle(m) : fmt.midSentence(fmt.muscle(m)),
        ],
        // In the order of the filter.
        [
          for (final t in ExerciseType.values)
            if (catalogEntry.types.contains(t))
              catalogEntry.primaryMuscles.isEmpty ? fmt.type(t) : fmt.midSentence(fmt.type(t)),
        ],
        [
          for (final q in catalogEntry.equipment)
            if (q != 'other') fmt.equipmentMidSentence(q),
        ],
      ],
    ].where((names) => names.isNotEmpty).map((names) => names.join(', '));
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: widget.goal == null
            ? Text(widget.header, style: StillsetFonts.label())
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(widget.goal!, key: const Key('detail.goal'), style: StillsetFonts.heading(22)),
                    const SizedBox(height: 2),
                    Text(widget.header, style: StillsetFonts.label()),
                  ],
                ),
              ),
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
                    tempo: ExerciseTempo.of(catalogEntry),
                    smooth: true,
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
                            Text(l.imageComing, style: TextStyle(color: StillsetColors.textTertiary)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(context.exerciseName(id, exercise?.name ?? catalogEntry!.name), style: StillsetFonts.heading(28)),
            if (facts.isNotEmpty) ...[
              const SizedBox(height: 4),
              // The dot stays with the word before it when the line breaks.
              Text(facts.join('\u00a0· '), style: TextStyle(color: StillsetColors.textSecondary)),
            ],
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
                            style: TextStyle(fontSize: 16, height: 1.5, color: StillsetColors.textSoft),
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
