import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/first_run_guide.dart';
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
    final l = context.l10n;
    final state = AppScope.of(context);
    final routines = state.routines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
          child: Text(l.routinesTitle, style: StillsetFonts.heading(32)),
        ),
        Expanded(
          child: routines.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    l.noRoutines,
                    style: const TextStyle(fontSize: 15, height: 1.5, color: StillsetColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: routines.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _Swipeable(
                    routine: routines[i],
                    child: _RoutineTile(routine: routines[i], units: units),
                  ),
                ),
        ),
        BottomAction(
          child: GuideHalo(
            step: GuideStep.newRoutine,
            through: GuideStep.saveRoutine,
            radius: 30,
            child: GradientButton(
              label: l.newRoutine,
              onPressed: () => openEditor(context, units),
            ),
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
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final details = [
      fmt.exercises(routine.exercises.length),
      fmt.minutes(routine.estimatedDuration),
      if (routine.isWarmUp) l.warmUpTag,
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
            tooltip: l.startRoutine(routine.name),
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

/// Swipe right to duplicate a routine, left to delete it (after asking).
class _Swipeable extends StatelessWidget {
  const _Swipeable({required this.routine, required this.child});

  final Routine routine;
  final Widget child;

  Future<bool> _confirm(BuildContext context, DismissDirection direction) async {
    final l = context.l10n;
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (direction == DismissDirection.startToEnd) {
      await state.duplicateRoutine(routine, name: l.copyName(routine.name));
      messenger.showSnackBar(SnackBar(content: Text(l.routineDuplicated)));
      // The copy appears below; this one stays where it is.
      return false;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteRoutineTitle),
        content: Text(l.deleteRoutineBody(routine.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          TextButton(
            key: const Key('routines.confirmDelete'),
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: StillsetColors.danger),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Dismissible(
      key: ValueKey('routine-${routine.id}'),
      confirmDismiss: (direction) => _confirm(context, direction),
      onDismissed: (_) async {
        // One save after the other: both write the same file.
        final state = AppScope.of(context);
        await state.deleteRoutine(routine.id);
        await state.markSwipeLearned();
      },
      background: SwipeBackground(
        alignment: Alignment.centerLeft,
        color: StillsetColors.work,
        icon: Icons.copy_rounded,
        label: l.duplicateRoutine,
      ),
      secondaryBackground: SwipeBackground(
        alignment: Alignment.centerRight,
        color: StillsetColors.danger,
        icon: Icons.delete_outline_rounded,
        label: l.delete,
      ),
      child: child,
    );
  }
}

