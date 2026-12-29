import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../models/week_plan.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/exercise_menu.dart';
import '../widgets/format.dart';
import '../widgets/routine_row.dart';
import '../workout/reminders.dart';
import 'player_screen.dart';
import 'routine_editor_screen.dart';
import 'routines_screen.dart';

/// The two things to do with a day that has a workout to do now.
enum DayAction { start, edit }

/// The menu of the day's card, with the names of the [routines] to do now.
/// Null when it is closed without choosing.
Future<DayAction?> showDayMenu(BuildContext context, {required List<Routine> routines, required int weekday}) {
  final l = context.l10n;
  final fmt = Fmt.of(context);
  final sides = AppScope.of(context).workoutPrefs.sides;
  final exercises = fmt.exercises(routines.fold(0, (n, r) => n + r.exercises.length));
  final time = fmt.minutes(routines.fold(Duration.zero, (d, r) => d + r.estimatedDuration(sides)));
  return showModalBottomSheet<DayAction>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(routines.map((r) => r.name).join(' + '), style: StillsetFonts.heading(22)),
            const SizedBox(height: 12),
            SheetMenuRow(
              key: const Key('dayMenu.start'),
              icon: Icons.play_arrow_rounded,
              title: l.start,
              detail: '$exercises · $time',
              main: true,
              onTap: () => Navigator.pop(context, DayAction.start),
            ),
            SheetMenuRow(
              key: const Key('dayMenu.edit'),
              icon: Icons.edit_outlined,
              title: l.edit,
              detail: l.changeDay(fmt.weekday(weekday)),
              onTap: () => Navigator.pop(context, DayAction.edit),
            ),
          ],
        ),
      ),
    ),
  );
}

/// What a day holds, from the bottom of Settimana: its routines, the workouts
/// they make and the reminder. The changes go in [draft]; true with "Fine".
Future<bool> showDaySheet(
  BuildContext context, {
  required DayDraft draft,
  required int weekday,
  required bool past,
  required UnitSystem units,
  WorkoutReminders? reminders,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _DaySheet(draft: draft, weekday: weekday, past: past, units: units, reminders: reminders),
    ) ??
    false;

/// The changes to a day before "Fine".
class DayDraft {
  DayDraft(this._before, {required this.everyWeek})
      : _everyWeekBefore = everyWeek,
        ids = [..._before.routineIds],
        linked = {for (final i in _before.linkedToNext) _before.routineIds[i]},
        reminder = _before.reminder;

  final DayPlan _before;
  final bool _everyWeekBefore;
  final List<String> ids;

  /// Routines joined to the one after them, in one workout.
  final Set<String> linked;
  bool everyWeek;

  /// "Ricordamelo alle", in minutes after midnight; null for none.
  int? reminder;

  void toggle(String id) {
    if (!ids.remove(id)) ids.add(id);
    linked.remove(id);
  }

  void link(String id) {
    if (!linked.remove(id)) linked.add(id);
  }

  DayPlan get plan => DayPlan(
        routineIds: List.of(ids),
        linkedToNext: {
          for (var i = 0; i < ids.length - 1; i++)
            if (linked.contains(ids[i])) i,
        },
        reminder: ids.isEmpty ? null : reminder,
      );

  bool get changed => plan != _before || everyWeek != _everyWeekBefore;
}

class _DaySheet extends StatefulWidget {
  const _DaySheet({
    required this.draft,
    required this.weekday,
    required this.past,
    required this.units,
    required this.reminders,
  });

  final DayDraft draft;
  final int weekday;

  /// Already gone by: it changes from the next week.
  final bool past;
  final UnitSystem units;

  /// Asks for the notification permission; null uses the phone's.
  final WorkoutReminders? reminders;

  @override
  State<_DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends State<_DaySheet> {
  DayDraft get _draft => widget.draft;

  Future<void> _setReminder(bool on) async {
    setState(() => _draft.reminder = on ? 18 * 60 : null);
    if (on) await (widget.reminders ?? LocalWorkoutReminders()).askPermission();
  }

  Future<void> _pickTime(int now) async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: now ~/ 60, minute: now % 60));
    if (picked != null && mounted) setState(() => _draft.reminder = picked.hour * 60 + picked.minute);
  }

  Future<Routine?> _open({Routine? routine}) => Navigator.of(context).push<Routine>(
        MaterialPageRoute(builder: (_) => RoutineEditorScreen(routine: routine, units: widget.units)),
      );

  Future<void> _new() async {
    final created = await _open();
    if (created != null && mounted) setState(() => _draft.ids.add(created.id));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = AppScope.of(context);
    final name = Fmt.of(context).weekday(widget.weekday);
    final inDay = [for (final id in _draft.ids) ?state.routineById(id)];

    Widget row(Routine r) => RoutineRow(
          key: ValueKey('row-${r.id}'),
          routine: r,
          weekday: widget.weekday,
          onOpen: () => _open(routine: r),
          onStart: () => startWorkout(context, routines: [r], units: widget.units),
          inDay: _draft.ids.contains(r.id),
          onToggle: () => setState(() => _draft.toggle(r.id)),
        );

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.whatOnDay(name), style: StillsetFonts.heading(21)),
                      const SizedBox(height: 4),
                      Text(l.editDayHint, style: TextStyle(fontSize: 13.5, color: StillsetColors.textSecondary)),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                _Pill(key: const Key('week.done'), label: l.finishEditing, onPressed: () => Navigator.pop(context, true)),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.past)
                    Text(l.fromNextWeek, style: TextStyle(fontSize: 13.5, color: StillsetColors.textSecondary))
                  else
                    SegmentedChoice<bool>(
                      options: {true: l.everyWeekday(name), false: l.thisWeekOnly},
                      selected: _draft.everyWeek,
                      onChanged: (v) => setState(() => _draft.everyWeek = v),
                    ),
                  const SizedBox(height: 6),
                  for (final (i, r) in inDay.indexed) ...[
                    row(r),
                    if (i < inDay.length - 1)
                      _LinkLine(
                        key: Key('week.link.$i'),
                        linked: _draft.linked.contains(r.id),
                        onTap: () => setState(() => _draft.link(r.id)),
                      ),
                  ],
                  if (inDay.isNotEmpty)
                    _ReminderRow(
                      minutes: _draft.reminder,
                      onToggle: _setReminder,
                      onPickTime: () => _pickTime(_draft.reminder ?? 18 * 60),
                    ),
                  for (final r in state.routines)
                    if (!_draft.ids.contains(r.id)) row(r),
                  Padding(
                    padding: const EdgeInsets.only(top: 18, bottom: 16),
                    child: Center(child: NewRoutineButton(key: const Key('week.newRoutine'), onPressed: _new)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The full button as wide as its word, beside a title.
class _Pill extends StatelessWidget {
  const _Pill({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 22),
        ),
        child: Text(label, style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600)),
      );
}

/// A row of the list of the day, over a thin line.
class _Line extends StatelessWidget {
  const _Line({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
        type: MaterialType.transparency,
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: StillsetColors.border))),
          child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 48), child: child),
        ),
      );
}

/// Between two routines of the same day: one workout, or two.
class _LinkLine extends StatelessWidget {
  const _LinkLine({super.key, required this.linked, required this.onTap});

  final bool linked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = linked ? StillsetColors.work : StillsetColors.textSecondary;
    return _Line(
      child: Semantics(
        toggled: linked,
        child: InkWell(
          onTap: onTap,
          child: Row(
            children: [
              Icon(linked ? Icons.link_rounded : Icons.link_off_rounded, size: 20, color: color),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  linked ? context.l10n.oneWorkout : context.l10n.separateWorkouts,
                  style: TextStyle(fontSize: 14, color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Ricordamelo alle 18:30", with the time to tap and a switch.
class _ReminderRow extends StatelessWidget {
  const _ReminderRow({required this.minutes, required this.onToggle, required this.onPickTime});

  final int? minutes;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final on = minutes != null;
    return _Line(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
        children: [
          Icon(Icons.notifications_none_rounded, size: 20, color: StillsetColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.reminderRemindAt, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 2),
                Text(l.reminderHint, style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
              ],
            ),
          ),
          if (on)
            Tooltip(
              message: l.reminderChangeTime,
              child: InkWell(
                key: const Key('week.reminderTime'),
                onTap: onPickTime,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: StillsetColors.surfaceRaised,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: StillsetColors.border),
                  ),
                  child: Text(
                    TimeOfDay(hour: minutes! ~/ 60, minute: minutes! % 60).format(context),
                    style: StillsetFonts.heading(17),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 6),
          Switch(key: const Key('week.reminder'), value: on, onChanged: onToggle),
        ],
      ),
      ),
    );
  }
}
