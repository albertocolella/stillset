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
class ExerciseDetailScreen extends StatelessWidget {
  const ExerciseDetailScreen({super.key, required this.exercise, required this.catalogEntry, required this.header});

  final RoutineExercise exercise;
  final Exercise? catalogEntry;
  final String header;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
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
                  exerciseId: exercise.exerciseId,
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
          Text(context.exerciseName(exercise.exerciseId, exercise.name), style: StillsetFonts.heading(28)),
          if (muscles.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(muscles.join(', '), style: const TextStyle(color: StillsetColors.textSecondary)),
          ],
          const SizedBox(height: 24),
          SectionLabel(l.yourNotes),
          const SizedBox(height: 8),
          Text(
            exercise.note ?? l.noNotes,
            style: const TextStyle(fontSize: 16, height: 1.5, color: Color(0xFFD4D4D8)),
          ),
        ],
      ),
    );
  }
}
