import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/format.dart';
import '../widgets/routine_row.dart';
import 'exercise_picker_screen.dart';
import 'player_screen.dart';
import 'routine_editor_screen.dart';

/// The Routine tab: the person's routines, today's first, each with its
/// button to start it, and beside them all the exercises.
class RoutinesScreen extends StatefulWidget {
  const RoutinesScreen({super.key, required this.units, required this.today});

  final UnitSystem units;
  final DateTime today;

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  bool _exercises = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          // The same marks as the tabs above, without a second frame. Large
          // text shrinks the two words rather than breaking them.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                _title(l.tabRoutines, exercises: false),
                const SizedBox(width: 4),
                _title(l.tabExercises, exercises: true),
              ],
            ),
          ),
        ),
        Expanded(child: _exercises ? const ExercisePickerScreen.browsing() : _routines(context)),
      ],
    );
  }

  Widget _title(String text, {required bool exercises}) {
    final on = exercises == _exercises;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        key: Key(exercises ? 'routines.exercises' : 'routines.own'),
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
          setState(() => _exercises = exercises);
        },
        borderRadius: BorderRadius.circular(22),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          constraints: const BoxConstraints(minHeight: 44),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          decoration: BoxDecoration(
            color: on ? StillsetColors.work.withValues(alpha: .17) : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            text,
            style: StillsetFonts.weight(
              TextStyle(fontSize: 14, color: on ? StillsetColors.work : StillsetColors.textSecondary),
              FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _routines(BuildContext context) {
    final state = AppScope.of(context);
    final due = state.weekPlan.forDate(widget.today).routineIds;
    final routines = [
      for (final id in due) ?state.routineById(id),
      for (final r in state.routines)
        if (!due.contains(r.id)) r,
    ];
    void open({Routine? routine, Set<int> days = const {}}) => Navigator.of(context).push<Routine>(
          MaterialPageRoute(builder: (_) => RoutineEditorScreen(routine: routine, days: days, units: widget.units)),
        );
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.list(
            children: [
              if (routines.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: Text(
                    context.l10n.noRoutines,
                    style: TextStyle(fontSize: 15, height: 1.5, color: StillsetColors.textSecondary),
                  ),
                ),
              for (final r in routines)
                RoutineRow(
                  key: ValueKey('row-${r.id}'),
                  routine: r,
                  weekday: widget.today.weekday,
                  onOpen: () => open(routine: r),
                  onStart: () => startWorkout(context, routines: [r], units: widget.units),
                ),
            ],
          ),
        ),
        // After the last routine, or at the bottom of the screen.
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: NewRoutineButton(
                key: const Key('routines.new'),
                // The first routine is for today, unless its page says otherwise.
                onPressed: () => open(days: routines.isEmpty ? {widget.today.weekday} : const {}),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Nuova routine", outlined.
class NewRoutineButton extends StatelessWidget {
  const NewRoutineButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            foregroundColor: StillsetColors.textPrimary,
            side: BorderSide(color: StillsetColors.textTertiary),
            shape: const StadiumBorder(),
          ),
          icon: const Icon(Icons.add_rounded, size: 22),
          label: Text(
            context.l10n.newRoutine,
            style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600),
          ),
        ),
      );
}
