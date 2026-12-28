import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../models/week_plan.dart';
import '../pro/pro.dart';
import '../pro/pro_screen.dart';
import '../theme/stillset_theme.dart';
import '../widgets/backup_actions.dart';
import '../widgets/common.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/format.dart';
import '../widgets/hold_button.dart';
import '../widgets/home_tabs.dart';
import '../widgets/routine_row.dart';
import '../widgets/week_ring.dart';
import '../workout/reminders.dart';
import '../workout/session_log.dart';
import 'player_screen.dart';
import 'routine_editor_screen.dart';

/// The Settimana tab: the day chosen on the ring, today at first, then its
/// routines and all the others. Under the day's routines is the button to
/// change them, right here.
class WeekScreen extends StatefulWidget {
  const WeekScreen({super.key, required this.units, this.today, this.reminders});

  final UnitSystem units;

  /// Fixed in tests; the real date otherwise.
  final DateTime? today;

  /// Asks for the notification permission when a reminder is set; null
  /// uses the phone's.
  final WorkoutReminders? reminders;

  @override
  State<WeekScreen> createState() => _WeekScreenState();
}

class _WeekScreenState extends State<WeekScreen> with SingleTickerProviderStateMixin {
  /// The weekday being looked at, from 1; null for today, whichever it is.
  int? _picked;
  _Draft? _draft;

  /// The ring fills, then the rest comes in.
  late final _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));
  final _scroll = ScrollController();
  final _ringKey = GlobalKey();

  /// Another day was chosen while changing one: back up once the finger is
  /// off, or the ring would move away from under it.
  bool _rises = false;
  late ScaffoldMessengerState _messenger;
  late String _undone;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.of(context);
    _undone = context.l10n.changesUndone;
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else if (_enter.isDismissed) {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    if (_draft?.changed ?? false) {
      final (messenger, undone) = (_messenger, _undone);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (messenger.mounted) messenger.showSnackBar(SnackBar(content: Text(undone)));
      });
    }
    _enter.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _scrollTo(double offset) {
    if (!_scroll.hasClients) return;
    final to = offset.clamp(0.0, _scroll.position.maxScrollExtent);
    MediaQuery.disableAnimationsOf(context)
        ? _scroll.jumpTo(to)
        : _scroll.animateTo(to, duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
  }

  void _edit(DateTime date, {required bool past}) {
    final week = AppScope.of(context).weekPlan;
    setState(() => _draft = _Draft(week.forDate(date), everyWeek: past || !week.hasOverride(date)));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ring = _ringKey.currentContext?.findRenderObject();
      final page = context.findRenderObject();
      if (ring is! RenderBox || page == null || !_scroll.hasClients) return;
      // To the routines, but no further than the top of the ring.
      _scrollTo(_scroll.offset + ring.localToGlobal(Offset.zero, ancestor: page).dy);
    });
  }

  Future<void> _save(DateTime date) async {
    final draft = _draft;
    if (draft == null) return;
    setState(() => _draft = null);
    _scrollTo(0);
    if (draft.changed) await AppScope.of(context).assignDay(date, draft.plan, everyWeek: draft.everyWeek);
  }

  /// Leaves the day as it was before "Cambia".
  void _cancel() {
    if (_draft?.changed ?? false) _messenger.showSnackBar(SnackBar(content: Text(_undone)));
    setState(() => _draft = null);
  }

  void _pick(int? weekday) {
    if (_draft != null) {
      _cancel();
      _rises = true;
    }
    setState(() => _picked = weekday);
  }

  void _rise() {
    if (_rises) _scrollTo(0);
    _rises = false;
  }

  Future<void> _setReminder(bool on) async {
    setState(() => _draft?.reminder = on ? 18 * 60 : null);
    if (on) await (widget.reminders ?? LocalWorkoutReminders()).askPermission();
  }

  Future<void> _pickTime(int now) async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: now ~/ 60, minute: now % 60));
    if (picked != null && mounted) setState(() => _draft?.reminder = picked.hour * 60 + picked.minute);
  }

  Future<Routine?> _open({Routine? routine, Set<int> days = const {}}) => Navigator.of(context).push<Routine>(
        MaterialPageRoute(builder: (_) => RoutineEditorScreen(routine: routine, days: days, units: widget.units)),
      );

  Future<void> _new(int weekday) async {
    final state = AppScope.of(context);
    final guide = GuideScope.maybeOf(context);
    // The first routine is for the day in sight, unless its page says
    // otherwise.
    final created = await _open(days: state.routines.isEmpty ? {weekday} : const {});
    if (created == null || !mounted) return;
    if (_draft case final draft?) setState(() => draft.ids.add(created.id));
    // The first routine is for another day: nothing to start today.
    if (guide?.step != null && state.weekPlan.forDate(widget.today ?? DateTime.now()).isRest) guide!.finish();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final now = widget.today ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekday = _picked ?? today.weekday;
    final date = DateUtils.addDaysToDate(today, weekday - today.weekday);
    final past = date.isBefore(today);
    final day = _Day.of(state, date, today: today);
    final draft = _draft;
    final paused = state.weekPlan.pauseOn(date) != null && !day.done;
    final pausedToday = state.weekPlan.pauseOn(today) != null;
    final name = fmt.weekday(weekday);
    final here = draft == null ? day.plan.routineIds : draft.ids;
    final inDay = [for (final id in here) ?state.routineById(id)];
    final others = [for (final r in state.routines) if (!here.contains(r.id)) r];
    final textScale = MediaQuery.textScalerOf(context).scale(10) / 10;

    Widget row(Routine r) => RoutineRow(
          key: ValueKey('row-${r.id}'),
          routine: r,
          weekday: weekday,
          onOpen: () => _open(routine: r),
          onStart: () => startWorkout(context, routines: [r], units: widget.units),
          inDay: draft == null ? null : here.contains(r.id),
          onToggle: draft == null ? null : () => setState(() => draft.toggle(r.id)),
        );

    final Widget card;
    if (paused && date == today) {
      card = _PausedCard(date: today);
    } else {
      final missed = date == today && !day.done ? state.missed(today) : null;
      final left = missed == null ? '' : state.planNames(missed.plan);
      card = _DayCard(
        date: date,
        day: day,
        isToday: date == today,
        paused: paused,
        past: past,
        oneOff: state.weekPlan.hasOverride(date),
        onStart: () => _startSession(context, day.sessions[day.next], day: today, units: widget.units),
        onToday: () {
          _pick(null);
          _rise();
        },
        resume: left.isEmpty ? null : (l.resumeOr(left), () => state.resumeFrom(missed!, now: now)),
      );
    }

    final body = [
      if (paused && date == today) ...[
        const SizedBox(height: 14),
        HoldOrConfirm(
          key: const Key('week.endPause'),
          label: l.pauseEnd,
          question: l.pauseEndConfirm,
          onDone: () => state.endPause(now),
        ),
      ],
      if (state.backupReminderDue(now) && draft == null) ...[
        const SizedBox(height: 14),
        _BackupReminder(now: now),
      ],
      if (state.routines.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Text(
            l.noRoutines,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, height: 1.5, color: StillsetColors.textSecondary),
          ),
        ),
      if (draft != null) ...[
        const SizedBox(height: 14),
        Row(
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
            _Pill(key: const Key('week.done'), label: l.finishEditing, onPressed: () => _save(date)),
          ],
        ),
        const SizedBox(height: 12),
        if (past)
          Text(l.fromNextWeek, style: TextStyle(fontSize: 13.5, color: StillsetColors.textSecondary))
        else
          SegmentedChoice<bool>(
            options: {true: l.everyWeekday(name), false: l.thisWeekOnly},
            selected: draft.everyWeek,
            onChanged: (v) => setState(() => draft.everyWeek = v),
          ),
      ],
      const SizedBox(height: 6),
      for (final (i, r) in inDay.indexed) ...[
        row(r),
        if (draft != null && i < inDay.length - 1) _LinkLine(
          key: Key('week.link.$i'),
          linked: draft.linked.contains(r.id),
          onTap: () => setState(() => draft.link(r.id)),
        ),
      ],
      if (draft != null && inDay.isNotEmpty)
        _ReminderRow(
          minutes: draft.reminder,
          onToggle: _setReminder,
          onPickTime: () => _pickTime(draft.reminder ?? 18 * 60),
        ),
      if (draft == null && state.routines.isNotEmpty)
        _Line(
          child: InkWell(
            key: const Key('week.edit'),
            onTap: () => _edit(date, past: past),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 18, color: StillsetColors.textSecondary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      inDay.isEmpty ? l.addToDay(name) : l.changeDay(name),
                      style: StillsetFonts.weight(
                        TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                        FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      for (final r in others) row(r),
    ];
    final shown = CurvedAnimation(parent: _enter, curve: const Interval(WeekRing.filled, 1));

    return PopScope(
      canPop: draft == null,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _cancel();
        _scrollTo(0);
      },
      child: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.list(
              children: [
                FadeTransition(
                  opacity: shown,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: draft == null ? 1 : .3,
                    child: ConstrainedBox(
                      // The ring is where the workout has it.
                      constraints: BoxConstraints(
                        minHeight: PlayerScreen.ringTop(textScale) - HomeTabs.height - HomeTabs.top,
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        heightFactor: 1,
                        child: Padding(padding: const EdgeInsets.fromLTRB(0, 8, 0, 6), child: card),
                      ),
                    ),
                  ),
                ),
                Center(
                  key: _ringKey,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: WeekRing(
                      key: const Key('week.ring'),
                      letters: [for (var d = 1; d <= 7; d++) fmt.weekdayLetter(d)],
                      names: [
                        for (var d = 1; d <= 7; d++) d == today.weekday ? '${fmt.weekday(d)}, ${l.today}' : fmt.weekday(d),
                      ],
                      label: l.thisWeek,
                      today: today.weekday - 1,
                      todayDone: _Day.of(state, today, today: today).done,
                      selected: weekday - 1,
                      planned: {
                        for (var d = 1; d <= 7; d++)
                          if (!state.weekPlan.dueOn(DateUtils.addDaysToDate(today, d - today.weekday)).isRest) d - 1,
                      },
                      paused: pausedToday,
                      enter: _enter,
                      onSelect: (i) => _pick(i + 1 == today.weekday ? null : i + 1),
                      onRelease: _rise,
                      child: state.routines.isEmpty && !day.done ? null : _Middle(day: day, paused: paused, isToday: date == today),
                    ),
                  ),
                ),
                FadeTransition(
                  opacity: shown,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: body),
                ),
              ],
            ),
          ),
          // After the last routine, or at the bottom of the screen.
          SliverFillRemaining(
            hasScrollBody: false,
            child: FadeTransition(
              opacity: shown,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                  child: GuideHalo(
                    step: GuideStep.newRoutine,
                    through: GuideStep.saveRoutine,
                    radius: 26,
                    reveal: true,
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        key: const Key('week.newRoutine'),
                        onPressed: () => _new(weekday),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          foregroundColor: StillsetColors.textPrimary,
                          side: BorderSide(color: StillsetColors.textTertiary),
                          shape: const StadiumBorder(),
                        ),
                        icon: const Icon(Icons.add_rounded, size: 22),
                        label: Text(
                          l.newRoutine,
                          style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The changes to a day before "Fine".
class _Draft {
  _Draft(this._before, {required this.everyWeek})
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

/// What a day holds, or held.
class _Day {
  _Day._(this.plan, this.sessions, this.next, this.logs, this.done);

  factory _Day.of(AppState state, DateTime date, {required DateTime today}) {
    final plan = state.weekPlan.forDate(date);
    final (sessions, next) = _sessionsOf(state, date);
    final logs = _logsOf(state, date).toList();
    // A routine that was not planned counts as the day's workout; a warm-up
    // alone does not.
    bool other(String id) => !plan.routineIds.contains(id) && !(state.routineById(id)?.isWarmUp ?? false);
    final done = logs.isNotEmpty &&
        (date.isBefore(today) || next == sessions.length || logs.any((log) => log.routineIds.any(other)));
    return _Day._(plan, sessions, next, logs, done);
  }

  final DayPlan plan;

  /// Its sessions, each one or more linked routines.
  final List<List<Routine>> sessions;

  /// The first session not done yet; equal to the length when all are.
  final int next;
  final List<SessionLog> logs;
  final bool done;

  int get minutesDone => (logs.fold(0, (s, log) => s + log.activeTime.inSeconds) / 60).ceil();
}

/// The sessions planned for [day], each one or more linked routines, and the
/// first one not done yet; equal to the length when all are.
(List<List<Routine>>, int) _sessionsOf(AppState state, DateTime day) {
  final sessions = [
    for (final s in state.weekPlan.forDate(day).sessions)
      [for (final id in s) ?state.routineById(id)],
  ].where((s) => s.isNotEmpty).toList();
  // Sessions already done, matched by their routines.
  final done = [for (final log in _logsOf(state, day)) log.routineIds.toSet()];
  var next = 0;
  while (next < sessions.length && done.any((ids) => sessions[next].every((r) => ids.contains(r.id)))) {
    next++;
  }
  return (sessions, next);
}

Iterable<SessionLog> _logsOf(AppState state, DateTime day) =>
    state.sessions.where((log) => DateUtils.isSameDay(log.startedAt, day));

Future<void> _startSession(
  BuildContext context,
  List<Routine> session, {
  required DateTime day,
  required UnitSystem units,
}) {
  final state = AppScope.of(context);
  // Warm-ups marked "in testa a ogni allenamento" open the first workout of
  // the day.
  final warmUps = _logsOf(state, day).isEmpty
      ? [for (final w in state.prependedWarmUps) if (!session.contains(w)) w]
      : const <Routine>[];
  return startWorkout(context, routines: [...warmUps, ...session], units: units);
}

/// Starts the next workout planned for [day], as its "Inizia" button does.
/// Nothing when they are all done.
Future<void> startPlannedWorkout(BuildContext context, {required DateTime day, required UnitSystem units}) {
  final (sessions, next) = _sessionsOf(AppScope.of(context), day);
  if (next == sessions.length) return Future.value();
  return _startSession(context, sessions[next], day: day, units: units);
}

/// Inside the ring: how long the day's workout is, or that it is done.
class _Middle extends StatelessWidget {
  const _Middle({required this.day, required this.paused, required this.isToday});

  final _Day day;
  final bool paused;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final small = TextStyle(fontSize: 14, color: StillsetColors.textSecondary);
    if (day.done) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 56, color: StillsetColors.work),
          Text('${day.minutesDone} min', style: small),
        ],
      );
    }
    if (paused || day.sessions.isEmpty) {
      return Text(
        paused ? l.pausedNow : l.restDay,
        style: StillsetFonts.heading(26, color: paused ? StillsetColors.rest : null),
      );
    }
    final sides = AppScope.of(context).workoutPrefs.sides;
    final left = isToday ? day.sessions.skip(day.next) : day.sessions;
    final seconds = left.expand((s) => s).fold(0, (s, r) => s + r.estimatedDuration(sides).inSeconds);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('${(seconds / 60).ceil()}', style: StillsetFonts.heading(60)),
        Text(l.minutesWord, style: small),
      ],
    );
  }
}

/// The day being looked at, over the ring: what there is to do, and "Inizia"
/// when it is today.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.date,
    required this.day,
    required this.isToday,
    required this.past,
    required this.paused,
    required this.oneOff,
    required this.onStart,
    required this.onToday,
    required this.resume,
  });

  final DateTime date;
  final _Day day;
  final bool isToday;
  final bool past;
  final bool paused;
  final bool oneOff;
  final VoidCallback onStart;
  final VoidCallback onToday;

  /// The one workout left behind, if any: what to say, and how to take it up.
  final (String, VoidCallback)? resume;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final sides = AppScope.of(context).workoutPrefs.sides;
    final many = isToday && !day.done && day.sessions.length > 1;
    // Today the workout to do now; on another day all of them.
    final now = isToday && !day.done && day.sessions.isNotEmpty ? [day.sessions[day.next]] : day.sessions;
    final routines = now.expand((s) => s);
    final names = day.done
        ? day.logs.map((log) => log.title).join(' · ')
        : now.map((s) => s.map((r) => r.name).join(' + ')).join(' · ');
    final reminder = day.done || past || day.sessions.isEmpty ? null : day.plan.reminder;
    final details = TextStyle(fontSize: 14, color: StillsetColors.textSecondary);
    final button = switch ((isToday, day.done)) {
      (_, true) when isToday => Column(
          children: [
            Icon(Icons.check_circle_rounded, size: 28, color: StillsetColors.work),
            const SizedBox(height: 2),
            Text(l.done, style: details.copyWith(fontSize: 12)),
          ],
        ),
      (true, _) => day.sessions.isEmpty
          ? null
          : GuideHalo(
              step: GuideStep.start,
              radius: 24,
              reveal: true,
              child: _Pill(key: const Key('week.start'), label: l.start, onPressed: onStart),
            ),
      _ => TextButton(key: const Key('week.today'), onPressed: onToday, child: Text(l.backToToday)),
    };
    final then = many && day.next < day.sessions.length - 1 ? day.sessions[day.next + 1] : null;
    return _TopCard(
      date: date,
      isToday: isToday,
      trailing: paused
          ? l.pausedTag
          : oneOff && !day.done
              ? l.thisWeekOnlyTag
              : many
                  ? l.sessionOf(day.next + 1, day.sessions.length)
                  : null,
      trailingColor: paused || oneOff ? StillsetColors.rest : StillsetColors.textTertiary,
      button: button,
      below: [
        if (resume case (final label, final onTap))
          _QuietButton(key: const Key('week.resumeOther'), label: label, onPressed: onTap)
        else if (then != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l.thenSession(
                then.map((r) => r.name).join(' + '),
                fmt.exercises(then.fold(0, (n, r) => n + r.exercises.length)),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
            ),
          ),
      ],
      children: [
        // The card is as high on every day, or the ring would move under the
        // finger that goes through them.
        if (resume != null || then != null)
          _OneLine(Text(names.isEmpty ? l.restDay : names, style: StillsetFonts.heading(names.length > 17 ? 18 : 23)))
        else
          Text(
            names.isEmpty ? l.restDay : names,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: StillsetFonts.heading(switch (names.length) { > 34 => 16, > 17 => 18, _ => 23 }),
          ),
        const SizedBox(height: 4),
        if (day.done)
          _OneLine(Text(
            '${fmt.exercises(day.logs.fold(0, (n, log) => n + log.completedExercises))} · ${day.minutesDone} min',
            style: details,
          ))
        else if (names.isEmpty)
          _OneLine(Text(l.nothingPlanned, style: details))
        else
          _OneLine(Text.rich(
            TextSpan(children: [
              TextSpan(
                text: '${fmt.exercises(routines.fold(0, (n, r) => n + r.exercises.length))} · '
                    '${fmt.minutes(routines.fold(Duration.zero, (d, r) => d + r.estimatedDuration(sides)))}',
              ),
              if (reminder != null) ...[
                const TextSpan(text: ' · '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Icon(
                    Icons.notifications_rounded,
                    size: 14,
                    color: StillsetColors.textSecondary,
                    semanticLabel: l.reminderRemindAt,
                  ),
                ),
                TextSpan(
                  text: ' ${TimeOfDay(hour: reminder ~/ 60, minute: reminder % 60).format(context)}',
                ),
              ],
            ]),
            style: details,
          )),
      ],
    );
  }
}

/// A text that gets smaller to stay on one line.
class _OneLine extends StatelessWidget {
  const _OneLine(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => FittedBox(fit: BoxFit.scaleDown, child: child);
}

/// The card over the ring, with the day and the date on top.
class _TopCard extends StatelessWidget {
  const _TopCard({
    super.key,
    required this.date,
    required this.isToday,
    required this.children,
    this.trailing,
    this.trailingColor,
    this.button,
    this.below = const [],
  });

  final DateTime date;
  final bool isToday;

  /// Beside the date.
  final String? trailing;
  final Color? trailingColor;
  final List<Widget> children;
  final Widget? button;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final fmt = Fmt.of(context);
    final label = '${isToday ? '${context.l10n.today} · ' : ''}${fmt.weekday(date.weekday)} ${date.day}';
    final large = MediaQuery.textScalerOf(context).scale(10) >= 14;
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 14, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _OneLine(
                      Row(children: [
                        Text(
                          label.toUpperCase(),
                          style: StillsetFonts.label(color: isToday ? StillsetColors.work : null),
                        ),
                        if (trailing case final t?) ...[
                          const SizedBox(width: 10),
                          Text(t, style: TextStyle(fontSize: 13, color: trailingColor)),
                        ],
                        if (ProScope.of(context).unlocked) ...[
                          const SizedBox(width: 10),
                          const SizedBox(height: 16, child: FittedBox(child: ProBadge(key: Key('week.proBadge')))),
                        ],
                      ]),
                    ),
                    const SizedBox(height: 5),
                    ...children,
                  ],
                ),
              ),
              if (button != null && !large) ...[const SizedBox(width: 12), button!],
            ],
          ),
          // With large text the button would leave no room for the name.
          if (button != null && large) ...[const SizedBox(height: 10), Center(child: button)],
          ...below,
        ],
      ),
    );
  }
}

/// Today during a pause; the way out of it is under the ring.
class _PausedCard extends StatelessWidget {
  const _PausedCard({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _TopCard(
      key: const Key('week.paused'),
      date: date,
      isToday: true,
      children: [
        Text(l.pausedNow, style: StillsetFonts.heading(23, color: StillsetColors.rest)),
        const SizedBox(height: 4),
        Text(l.pausedNote, style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
      ],
    );
  }
}

/// A line that can be tapped, for what should not stand out.
class _QuietButton extends StatelessWidget {
  const _QuietButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 32),
          child: Align(
            alignment: AlignmentDirectional.bottomStart,
            heightFactor: 1,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: StillsetColors.textSoft),
            ),
          ),
        ),
      );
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

/// A row of the list under the ring, over a thin line.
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

/// Once a month, a nudge to export the data: the free app makes no copies
/// by itself.
class _BackupReminder extends StatelessWidget {
  const _BackupReminder({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = AppScope.of(context);
    return SurfaceCard(
      key: const Key('week.backupReminder'),
      padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.save_alt_rounded, size: 20, color: StillsetColors.work),
              const SizedBox(width: 10),
              Expanded(child: Text(l.backupReminderTitle, style: const TextStyle(fontSize: 15))),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(BackupActions.note(context),
                style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                key: const Key('week.backupLater'),
                onPressed: () => state.dismissBackupReminder(now),
                child: Text(l.later),
              ),
              TextButton(
                key: const Key('week.backupExport'),
                onPressed: () => BackupActions.export(context),
                child: Text(l.backupReminderAction),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
