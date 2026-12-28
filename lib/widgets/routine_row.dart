import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import 'common.dart';
import 'format.dart';

/// A routine in its list: its name, how long it is, the days it is on, and a
/// button to start it. Swiped right it is duplicated, left it is deleted.
/// While a day is being changed in Settimana the button adds it to the day or takes it off.
class RoutineRow extends StatelessWidget {
  const RoutineRow({
    super.key,
    required this.routine,
    required this.weekday,
    required this.onOpen,
    required this.onStart,
    this.inDay,
    this.onToggle,
  });

  final Routine routine;

  /// The day being looked at, from 1, lit among the routine's days.
  final int weekday;
  final VoidCallback onOpen;
  final VoidCallback onStart;

  /// Whether the day being changed has it; null when none is being changed.
  final bool? inDay;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final week = AppScope.of(context).weekPlan;
    final inDay = this.inDay;
    final days = [for (var d = 1; d <= 7; d++) if (week.forWeekday(d).routineIds.contains(routine.id)) d];
    final row = Material(
      type: MaterialType.transparency,
      child: InkWell(
        // While a day is being changed the whole row answers.
        onTap: inDay == null ? onOpen : onToggle,
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: StillsetColors.border))),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 62),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(routine.name,
                            style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600)),
                        const SizedBox(height: 3),
                        Text(
                          [
                            fmt.exercises(routine.exercises.length),
                            fmt.minutes(routine.estimatedDuration(fmt.sides)),
                            if (routine.isWarmUp) l.warmUpTag,
                          ].join(' · '),
                          style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                if (days.isNotEmpty) ...[
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 104),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text.rich(
                        TextSpan(children: [
                          for (final (i, d) in days.indexed)
                            TextSpan(
                              text: '${i == 0 ? '' : ' '}${fmt.weekdayLetter(d)}',
                              style: d == weekday ? TextStyle(color: StillsetColors.work) : null,
                            ),
                        ]),
                        semanticsLabel: days.map(fmt.weekday).join(', '),
                        style: StillsetFonts.weight(
                          TextStyle(fontSize: 13, letterSpacing: 1, color: StillsetColors.textSecondary),
                          FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                IconButton(
                  key: Key(inDay == null ? 'routines.start.${routine.id}' : 'week.toggle.${routine.id}'),
                  tooltip: switch (inDay) {
                    null => l.startRoutine(routine.name),
                    true => l.removeNamed(routine.name),
                    false => l.addNamed(routine.name),
                  },
                  onPressed: inDay == null ? onStart : onToggle,
                  style: IconButton.styleFrom(
                    backgroundColor: StillsetColors.surfaceRaised,
                    foregroundColor: inDay == true ? StillsetColors.textSecondary : StillsetColors.work,
                    fixedSize: const Size.square(36),
                    minimumSize: const Size.square(36),
                    padding: EdgeInsets.zero,
                  ),
                  icon: Icon(
                    switch (inDay) {
                      null => Icons.play_arrow_rounded,
                      true => Icons.remove_rounded,
                      false => Icons.add_rounded,
                    },
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Dismissible(
      key: ValueKey('routine-${routine.id}'),
      direction: inDay == null ? DismissDirection.horizontal : DismissDirection.none,
      confirmDismiss: (direction) => _confirm(context, direction),
      onDismissed: (_) => AppScope.of(context).deleteRoutine(routine.id),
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
      child: row,
    );
  }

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
}
