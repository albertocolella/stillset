import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/exercise_drawing.dart';
import '../widgets/exercise_photo.dart';
import '../widgets/format.dart';

/// The exercise image and notes at full size. The workout stays paused while
/// it is open.
///
/// [ExerciseDetailScreen.choosing] is the same screen for an exercise of the
/// list, before it is in a routine: equipment instead of notes, and a button
/// that adds it, or takes it away again. It pops with true when that is
/// tapped.
class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise, required this.catalogEntry, required this.header})
      : picked = null;

  const ExerciseDetailScreen.choosing({super.key, required Exercise this.catalogEntry, required bool this.picked})
      : exercise = null,
        header = '';

  final RoutineExercise? exercise;
  final Exercise? catalogEntry;
  final String header;

  /// Whether it is already chosen in the list; null in the workout.
  final bool? picked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final exercise = this.exercise;
    final picked = this.picked;
    final id = exercise?.exerciseId ?? catalogEntry!.id;
    final equipment = [
      for (final q in catalogEntry?.equipment ?? const <String>[])
        if (q != 'other') fmt.equipment(q),
    ];
    final muscles = [
      ...?catalogEntry?.primaryMuscles.map(fmt.muscle),
      ...?catalogEntry?.secondaryMuscles.map((m) => fmt.midSentence(fmt.muscle(m))),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: Text(header, style: StillsetFonts.label()),
        centerTitle: true,
        leading: IconButton(
          tooltip: l.close,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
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
                  sex: AppScope.maybeOf(context)?.profile?.sex,
                  placeholder: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.fitness_center_rounded, size: 48, color: StillsetColors.textTertiary),
                      const SizedBox(height: 8),
                      Text(l.imageComing, style: const TextStyle(color: StillsetColors.textTertiary)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(context.exerciseName(id, exercise?.name ?? catalogEntry!.name), style: StillsetFonts.heading(28)),
          if (muscles.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(muscles.join(', '), style: const TextStyle(color: StillsetColors.textSecondary)),
          ],
          if (exercise == null && equipment.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(equipment.join(', '), style: const TextStyle(color: StillsetColors.textSecondary)),
          ],
          if (exercise != null) ...[
            const SizedBox(height: 24),
            SectionLabel(l.yourNotes),
            const SizedBox(height: 8),
            Text(
              exercise.note ?? l.noNotes,
              style: const TextStyle(fontSize: 16, height: 1.5, color: Color(0xFFD4D4D8)),
            ),
          ],
        ],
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
                      label: l.addExercise,
                      onPressed: () => Navigator.of(context).pop(true),
                    ),
            ),
    );
  }
}
