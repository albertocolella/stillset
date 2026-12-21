import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import 'player_screen.dart';
import 'routine_editor_screen.dart';

/// The Routine tab: every routine, and a button to make a new one.
class RoutinesScreen extends StatelessWidget {
  const RoutinesScreen({super.key, required this.units});

  final UnitSystem units;

  static Future<Routine?> openEditor(BuildContext context, UnitSystem units, {Routine? routine}) =>
      Navigator.of(context).push<Routine>(MaterialPageRoute(
        builder: (_) => RoutineEditorScreen(routine: routine, units: units),
      ));

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final routines = state.routines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
          child: Text('Routine', style: StillsetFonts.heading(32)),
        ),
        Expanded(
          child: routines.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Ancora nessuna routine.\nCreane una e poi assegnala ai giorni della settimana.',
                    style: TextStyle(fontSize: 15, height: 1.5, color: StillsetColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: routines.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _RoutineTile(routine: routines[i], units: units),
                ),
        ),
        BottomAction(
          child: GradientButton(
            label: 'Nuova routine',
            onPressed: () => openEditor(context, units),
          ),
        ),
      ],
    );
  }
}

class _RoutineTile extends StatelessWidget {
  const _RoutineTile({required this.routine, required this.units});

  final Routine routine;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final details = [
      Fmt.exercises(routine.exercises.length),
      Fmt.minutes(routine.estimatedDuration),
      if (routine.isWarmUp) 'riscaldamento',
    ].join(' · ');
    return SurfaceCard(
      onTap: () => RoutinesScreen.openEditor(context, units, routine: routine),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(routine.name, style: StillsetFonts.heading(18)),
                const SizedBox(height: 4),
                Text(details, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
              ],
            ),
          ),
          IconButton(
            key: Key('routines.start.${routine.id}'),
            tooltip: 'Inizia ${routine.name}',
            onPressed: () => startWorkout(context, routines: [routine], units: units),
            style: IconButton.styleFrom(
              backgroundColor: StillsetColors.surfaceRaised,
              foregroundColor: StillsetColors.work,
            ),
            icon: const Icon(Icons.play_arrow_rounded),
          ),
        ],
      ),
    );
  }
}
