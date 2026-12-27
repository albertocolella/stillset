import 'package:intl/intl.dart' show toBeginningOfSentenceCase;
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../models/week_plan.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/guide_veil.dart';
import '../widgets/format.dart';
import '../workout/reminders.dart';
import 'routines_screen.dart';

/// Choose what a day holds: rest, or one or more routines in order, each one
/// optionally run on into the next. Applies to every week on that weekday or
/// to this date only.
class AssignDayScreen extends StatefulWidget {
  const AssignDayScreen({super.key, required this.date, required this.units, this.reminders});

  final DateTime date;
  final UnitSystem units;

  /// Asks for the notification permission when a reminder is set; null
  /// uses the phone's.
  final WorkoutReminders? reminders;

  @override
  State<AssignDayScreen> createState() => _AssignDayScreenState();
}

class _AssignDayScreenState extends State<AssignDayScreen> {
  late List<String> _selected;

  /// Routine ids joined to the routine after them.
  late Set<String> _linked;
  late bool _everyWeek;

  /// The weekdays the choice is saved on; the day the page was opened from
  /// is always one of them.
  late Set<int> _days = {widget.date.weekday};
  final _daysKey = GlobalKey();

  /// The lit days but the one the page was opened from, Monday first.
  List<int> get _otherDays => [for (var d = 1; d <= 7; d++) if (d != widget.date.weekday && _days.contains(d)) d];

  void _setDays(Set<int> days) {
    setState(() => _days = days);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _daysKey.currentContext;
      if (c == null) return;
      // The notes that just appeared may be below the fold.
      Scrollable.ensureVisible(c,
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          duration: const Duration(milliseconds: 200));
    });
  }
  bool _initialised = false;

  /// "Ricordamelo alle", in minutes after midnight; null for none.
  int? _reminder;

  /// The time offered when the reminder is turned on.
  static const _defaultReminder = 18 * 60;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialised) return;
    _initialised = true;
    final state = AppScope.of(context);
    final plan = state.weekPlan.forDate(widget.date);
    _selected = [...plan.routineIds];
    _linked = {for (final i in plan.linkedToNext) plan.routineIds[i]};
    _everyWeek = !state.weekPlan.hasOverride(widget.date);
    _reminder = plan.reminder;
  }

  Future<void> _setReminder(bool on) async {
    setState(() => _reminder = on ? _defaultReminder : null);
    if (on) await (widget.reminders ?? LocalWorkoutReminders()).askPermission();
  }

  Future<void> _pickTime() async {
    final current = _reminder ?? _defaultReminder;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked != null) setState(() => _reminder = picked.hour * 60 + picked.minute);
  }

  void _toggle(String id) => setState(() {
        if (!_selected.remove(id)) _selected.add(id);
        _linked.remove(id);
      });

  DayPlan get _plan => DayPlan(
        routineIds: List.of(_selected),
        linkedToNext: {
          for (var i = 0; i < _selected.length - 1; i++)
            if (_linked.contains(_selected[i])) i,
        },
        reminder: _selected.isEmpty ? null : _reminder,
      );

  Future<void> _save() async {
    final state = AppScope.of(context);
    final guide = GuideScope.maybeOf(context);
    await state.assignDay(widget.date, _plan, everyWeek: _everyWeek, alsoOn: _otherDays);
    // The first routine is for another day: nothing to start today.
    if (guide?.step != null && state.weekPlan.forDate(DateTime.now()).isRest) guide!.finish();
    if (mounted) Navigator.of(context).pop();
  }

  /// The date of [weekday] in the week of the page.
  DateTime _dateOf(int weekday) => DateUtils.addDaysToDate(widget.date, weekday - widget.date.weekday);

  String _dayName(int weekday) => toBeginningOfSentenceCase(Fmt.of(context).weekday(weekday));

  String _names(Iterable<String> ids) {
    final state = AppScope.of(context);
    return [for (final id in ids) ?state.routineById(id)?.name].join(', ');
  }

  String _planNames(DayPlan plan) {
    final names = _names(plan.routineIds);
    return names.isEmpty ? context.l10n.restDay : names;
  }

  /// What changes on the other lit days, and this week's one-off changes,
  /// which stay.
  List<Widget> _notes() {
    final l = context.l10n;
    final week = AppScope.of(context).weekPlan;
    final rest = _selected.isEmpty;
    final changed = <(String, String)>[];
    final kept = <(String, String)>[];
    for (final d in _otherDays) {
      final before = week.forWeekday(d);
      if (!before.isRest) {
        final added = _names(_selected.where((id) => !before.routineIds.contains(id)));
        if (rest) {
          changed.add((_dayName(d), _planNames(before)));
        } else if (added.isNotEmpty) {
          changed.add((_dayName(d), l.daysThen(_planNames(before), added)));
        }
      }
      if (week.hasOverride(_dateOf(d))) kept.add((_dayName(d), _planNames(week.forDate(_dateOf(d)))));
    }
    return [
      if (changed.isNotEmpty)
        _DaysNote(
          key: const Key('assign.changed'),
          icon: rest ? Icons.remove_circle_outline_rounded : Icons.playlist_add_rounded,
          color: rest ? StillsetColors.amber : StillsetColors.textPrimary,
          title: rest ? l.daysRemoved : l.daysAdded,
          rows: changed,
        ),
      if (kept.isNotEmpty)
        _DaysNote(
          key: const Key('assign.kept'),
          icon: Icons.event_rounded,
          color: StillsetColors.rest,
          title: l.daysKept,
          rows: kept,
        ),
    ];
  }

  String _reminderHint() {
    final l = context.l10n;
    if (!_everyWeek || _otherDays.isEmpty) return l.reminderHint;
    final week = AppScope.of(context).weekPlan;
    return [
      l.reminderManyDays,
      if (_reminder != null)
        for (final d in _otherDays)
          if (week.forWeekday(d) case DayPlan(isRest: false, :final reminder?) when reminder != _reminder)
            l.reminderKept(_dayName(d), TimeOfDay(hour: reminder ~/ 60, minute: reminder % 60).format(context)),
    ].join('\n');
  }

  Future<void> _newRoutine() async {
    final created = await RoutinesScreen.openEditor(context, widget.units);
    if (created != null) setState(() => _selected.add(created.id));
  }

  @override
  Widget build(BuildContext context) => GuideVeil(active: GuideScope.running(context), child: _screen(context));

  Widget _screen(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final routines = state.routines;
    final rest = _selected.isEmpty;
    // During the guide "Salva" waits for a routine: lime from the start, it
    // would draw the eye away from "Nuova routine".
    final waiting = rest &&
        GuideScope.running(context) &&
        state.weekPlan.forDate(widget.date).isRest;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(l.assignTitle, style: StillsetFonts.heading(20))),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(toBeginningOfSentenceCase(fmt.date(widget.date)), style: StillsetFonts.heading(26)),
          const SizedBox(height: 6),
          Text(l.assignHint,
              style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
          const SizedBox(height: 18),
          _ChoiceRow(
            key: const Key('assign.rest'),
            title: l.restDay,
            subtitle: l.noRoutine,
            // Not marked as chosen while the guide points at a routine.
            badge: rest && !GuideScope.running(context) ? const Icon(Icons.check_rounded, size: 16, color: StillsetColors.background) : null,
            onTap: () => setState(() {
              _selected.clear();
              _linked.clear();
            }),
          ),
          for (final r in routines) ...[
            const SizedBox(height: 10),
            GuideHalo(
              // Made earlier, by someone who left before saving the day.
              step: GuideStep.newRoutine,
              through: GuideStep.assignSave,
              enabled: rest && r == routines.first,
              child: _ChoiceRow(
              key: Key('assign.routine.${r.id}'),
              title: r.name,
              subtitle: '${fmt.exercises(r.exercises.length)} · ${fmt.minutes(r.estimatedDuration(fmt.sides))}',
              badge: _selected.contains(r.id)
                  ? Text('${_selected.indexOf(r.id) + 1}',
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700, color: StillsetColors.background))
                  : null,
              onTap: () => _toggle(r.id),
            ),
            ),
          ],
          const SizedBox(height: 10),
          GuideHalo(
            step: GuideStep.newRoutine,
            through: GuideStep.assignSave,
            enabled: routines.isEmpty,
            radius: 24,
            child: TextButton.icon(
              key: const Key('assign.newRoutine'),
              onPressed: _newRoutine,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.newRoutine),
            ),
          ),
          if (_selected.length > 1) ...[
            const SizedBox(height: 16),
            SectionLabel(l.sessions),
            const SizedBox(height: 4),
            Text(l.linkedHint,
                style: const TextStyle(fontSize: 13, color: StillsetColors.textTertiary)),
            for (var i = 0; i < _selected.length - 1; i++)
              SwitchListTile(
                key: Key('assign.link.$i'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                    '${state.routineById(_selected[i])?.name ?? ''} → ${state.routineById(_selected[i + 1])?.name ?? ''}'),
                subtitle: Text(l.linkToNext),
                value: _linked.contains(_selected[i]),
                onChanged: (v) => setState(() => v ? _linked.add(_selected[i]) : _linked.remove(_selected[i])),
              ),
          ],
          const SizedBox(height: 20),
          SectionLabel(l.appliesTo),
          const SizedBox(height: 8),
          SegmentedChoice<bool>(
            options: {true: l.everyWeek, false: l.thisWeekOnly},
            selected: _everyWeek,
            onChanged: (v) => setState(() => _everyWeek = v),
          ),
          Column(
            key: _daysKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            if (_everyWeek) ...[
              const SizedBox(height: 6),
              _DayCircles(start: widget.date.weekday, days: _days, onChanged: _setDays),
              ..._notes(),
            ] else ...[
              const SizedBox(height: 12),
              Text(
                l.thisWeekOnlyNote(fmt.date(widget.date), _planNames(state.weekPlan.forWeekday(widget.date.weekday))),
                style: const TextStyle(fontSize: 13, height: 1.4, color: StillsetColors.textSecondary),
              ),
            ],
          ],
          ),
          if (!rest) ...[
            const SizedBox(height: 20),
            SectionLabel(l.reminderSection),
            const SizedBox(height: 8),
            _ReminderRow(
                minutes: _reminder, hint: _reminderHint(), onToggle: _setReminder, onPickTime: _pickTime),
          ],
        ],
      ),
      bottomNavigationBar: BottomAction(
        child: GuideHalo(
          step: GuideStep.assignSave,
          from: GuideStep.newRoutine,
          enabled: !rest,
          radius: 30,
          child: GradientButton(
            key: const Key('assign.save'),
            label: _everyWeek && _days.length > 1 ? l.saveOnDays(_days.length) : l.save,
            onPressed: waiting ? null : _save,
          ),
        ),
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({super.key, required this.title, required this.subtitle, required this.badge, required this.onTap});

  final String title;
  final String subtitle;

  /// Shown in a filled circle when the row is chosen; null when it isn't.
  final Widget? badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final chosen = badge != null;
    return Semantics(
      selected: chosen,
      child: SurfaceCard(
        onTap: onTap,
        borderColor: chosen && !GuideScope.running(context) ? StillsetColors.work : null,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                ],
              ),
            ),
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: switch (chosen) {
                  true => GuideScope.running(context) ? StillsetColors.textPrimary : StillsetColors.work,
                  false => null,
                },
                border: chosen ? null : Border.all(color: StillsetColors.border, width: 2),
              ),
              child: badge,
            ),
          ],
        ),
      ),
    );
  }
}

/// "Ricordamelo alle 18:30", with the time to tap and a switch.
class _ReminderRow extends StatelessWidget {
  const _ReminderRow({required this.minutes, required this.hint, required this.onToggle, required this.onPickTime});


  final int? minutes;
  final String hint;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final on = minutes != null;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.reminderRemindAt, style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 2),
                Text(hint, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
              ],
            ),
          ),
          if (on)
            Tooltip(
              message: l.reminderChangeTime,
              child: InkWell(
                key: const Key('assign.reminderTime'),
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
          Switch(key: const Key('assign.reminder'), value: on, onChanged: onToggle),
        ],
      ),
    );
  }
}

/// L M M G V S D: the weekdays the choice is saved on.
class _DayCircles extends StatelessWidget {
  const _DayCircles({required this.start, required this.days, required this.onChanged});

  /// The day the page was opened from: always lit.
  final int start;
  final Set<int> days;
  final ValueChanged<Set<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final all = days.length == 7;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [for (var d = 1; d <= 7; d++) Expanded(child: _circle(context, fmt, d))]),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            key: const Key('assign.allDays'),
            onPressed: () => onChanged(all ? {start} : {1, 2, 3, 4, 5, 6, 7}),
            child: Text(all ? l.onlyDay(fmt.weekday(start)) : l.allDays),
          ),
        ),
      ],
    );
  }

  Widget _circle(BuildContext context, Fmt fmt, int day) {
    final lit = days.contains(day);
    final onTap = day == start ? null : () => onChanged(lit ? days.difference({day}) : {...days, day});
    return Semantics(
      button: onTap != null,
      selected: lit,
      label: fmt.weekday(day),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        key: Key('assign.day.$day'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 40),
              child: AspectRatio(
                aspectRatio: 1,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    // During the guide lime is only for what to tap.
                    color: switch (lit) {
                      true => GuideScope.running(context) ? StillsetColors.textPrimary : StillsetColors.work,
                      false => StillsetColors.surface,
                    },
                    border: lit ? null : Border.all(color: StillsetColors.border, width: 2),
                  ),
                  child: FittedBox(
                    child: Text(
                      fmt.weekdayLetter(day),
                      style: StillsetFonts.weight(
                        TextStyle(fontSize: 16, color: lit ? StillsetColors.background : StillsetColors.textSecondary),
                        FontWeight.w700,
                      ),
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
}

/// "Si aggiunge · Martedì: Gambe, poi Core A": what saving does to other days.
class _DaysNote extends StatelessWidget {
  const _DaysNote({super.key, required this.icon, required this.color, required this.title, required this.rows});

  final IconData icon;
  final Color color;
  final String title;
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 8),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(color: StillsetColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: StillsetColors.border)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
              for (final (day, what) in rows)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: '$day: ', style: const TextStyle(color: StillsetColors.textSecondary)),
                    TextSpan(text: what),
                  ]), style: const TextStyle(fontSize: 14)),
                ),
            ]),
          ),
        ]),
      );
}
