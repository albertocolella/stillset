import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../models/week_plan.dart';
import '../pro/pro.dart';
import '../pro/pro_screen.dart';
import '../theme/stillset_theme.dart';
import '../widgets/backup_actions.dart';
import '../widgets/above_ring.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/hold_button.dart';
import '../widgets/launch_ring.dart';
import '../widgets/week_ring.dart';
import '../workout/reminders.dart';
import '../workout/session_log.dart';
import 'day_sheet.dart';
import 'player_screen.dart';
import 'routine_editor_screen.dart';
import 'routines_screen.dart';

/// The Settimana tab: the day chosen on the ring, today at first, and the
/// button to change its routines, right here. The routines themselves are in
/// the tab beside it.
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

  /// The ring fills, then the rest comes in.
  late final _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 750));
  bool _fromFull = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _enter.value = 1;
    } else if (_enter.isDismissed && !_fromFull) {
      final launch = LaunchRing.end(context);
      if (launch == null) {
        _enter.forward();
      } else {
        // The launch ring ends full, in the same place: this one takes over.
        _fromFull = true;
        _enter.duration = const Duration(milliseconds: 1000);
        launch.then((_) {
          if (mounted) _enter.forward();
        });
      }
    }
  }

  @override
  void dispose() {
    _enter.dispose();
    super.dispose();
  }

  Future<void> _start(_Day day, DateTime date) =>
      _startSession(context, day.sessions[day.next], day: date, units: widget.units);

  /// A tap on the card of a day with a workout to do.
  Future<void> _menu(_Day day, DateTime date) async {
    final action = await showDayMenu(context, routines: day.sessions[day.next], weekday: date.weekday);
    if (!mounted) return;
    switch (action) {
      case DayAction.start:
        await _start(day, date);
      case DayAction.edit:
        await _edit(date, past: false);
      case null:
    }
  }

  Future<void> _edit(DateTime date, {required bool past}) async {
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final undone = context.l10n.changesUndone;
    final week = state.weekPlan;
    final draft = DayDraft(week.forDate(date), everyWeek: past || !week.hasOverride(date));
    final saved = await showDaySheet(
      context,
      draft: draft,
      weekday: date.weekday,
      past: past,
      units: widget.units,
      reminders: widget.reminders,
    );
    if (!draft.changed) return;
    if (saved) {
      await state.assignDay(date, draft.plan, everyWeek: draft.everyWeek);
    } else if (messenger.mounted) {
      messenger.showSnackBar(SnackBar(content: Text(undone)));
    }
  }

  void _pick(int? weekday) => setState(() => _picked = weekday);

  /// The first routine, for the day in sight unless its page says otherwise.
  Future<void> _new(int weekday) => Navigator.of(context).push<Routine>(
        MaterialPageRoute(builder: (_) => RoutineEditorScreen(days: {weekday}, units: widget.units)),
      );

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
    final paused = state.weekPlan.pauseOn(date) != null && !day.done;
    // The one workout left behind: today can take it up, or give it back.
    final open = date == today && !day.done && !paused;
    final resumed = open ? state.resumed(today) : null;
    final behind = resumed ?? (open ? state.missed(today) : null);
    final behindNames = behind == null ? '' : state.planNames(behind.plan);
    final pausedToday = state.weekPlan.pauseOn(today) != null;
    final name = fmt.weekday(weekday);
    final empty = !day.plan.routineIds.any((id) => state.routineById(id) != null);

    // With nothing to start, a menu would have one entry only.
    final ready = open && day.sessions.isNotEmpty;
    final change = state.routines.isEmpty
        ? null
        : (
            label: ready ? '${l.start}, ${l.edit}' : (empty ? l.addToDay(name) : l.changeDay(name)),
            onTap: () => ready ? _menu(day, date) : _edit(date, past: past),
          );
    final Widget card;
    if (paused && date == today) {
      card = _PausedCard(change: change);
    } else {
      card = _DayCard(
        day: day,
        isToday: date == today,
        paused: paused,
        past: past,
        // The card under the ring already says it of a workout taken up.
        oneOff: resumed == null && state.weekPlan.hasOverride(date),
        onStart: () => _start(day, date),
        change: change,
      );
    }

    final badge = ProScope.of(context).unlocked;
    final person = state.profile?.name.trim() ?? '';
    final corners = badge || person.isNotEmpty;
    final body = [
      Padding(padding: const EdgeInsets.only(top: 10), child: card),
      if (behindNames.isNotEmpty)
        _LeftBehind(
          title: (resumed == null ? l.pickUp : l.pickedUp)(behindNames, fmt.weekday(behind!.date.weekday)),
          // What it takes the place of: today's own.
          insteadOf: state.planNames(resumed == null ? day.plan : state.weekPlan.forWeekday(weekday)),
          action: resumed == null ? l.resume : l.undo,
          onPressed: () => resumed == null ? state.resumeFrom(behind, now: now) : state.backToPlanned(now),
        ),
      if (paused && date == today) ...[
        const SizedBox(height: 14),
        HoldOrConfirm(
          key: const Key('week.endPause'),
          label: l.pauseEnd,
          question: l.pauseEndConfirm,
          onDone: () => state.endPause(now),
        ),
      ],
      if (state.backupReminderDue(now)) ...[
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
      const SizedBox(height: 12),
    ];
    final shown = CurvedAnimation(parent: _enter, curve: const Interval(WeekRing.filled, 1));

    return CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList.list(
              children: [
                FadeTransition(
                  opacity: shown,
                  child: Stack(
                    children: [
                      AboveRing(
                        raised: AboveRing.raisedOn(context),
                        child: _Above(
                          date: date,
                          isToday: date == today,
                          roomy: AboveRing.hasRoomFor(context, _Above.more),
                          onToday: () => _pick(null),
                        ),
                      ),
                      if (corners)
                        Positioned(
                          top: 12,
                          left: 0,
                          right: 0,
                          height: 18,
                          child: Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: _OneLine(Text(
                                    person,
                                    key: const Key('week.person'),
                                    style: StillsetFonts.weight(
                                      TextStyle(fontSize: 15, height: 1.2, color: StillsetColors.textSecondary),
                                      FontWeight.w600,
                                    ),
                                  )),
                                ),
                              ),
                              if (badge) ...[
                                const SizedBox(width: 12),
                                const FittedBox(child: ProBadge(key: Key('week.proBadge'))),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: FillingRing.maxWidth),
                    child: WeekRing(
                      key: const Key('week.ring'),
                      letters: [for (var d = 1; d <= 7; d++) fmt.weekdayLetter(d)],
                      names: [
                        for (var d = 1; d <= 7; d++) d == today.weekday ? '${fmt.weekday(d)}, ${l.today}' : fmt.weekday(d),
                      ],
                      label: l.thisWeek,
                      today: today.weekday - 1,
                      selected: weekday - 1,
                      planned: {
                        for (var d = 1; d <= 7; d++)
                          if (!state.weekPlan.dueOn(DateUtils.addDaysToDate(today, d - today.weekday)).isRest) d - 1,
                      },
                      paused: pausedToday,
                      enter: _enter,
                      fromFull: _fromFull,
                      onSelect: (i) => _pick(i + 1 == today.weekday ? null : i + 1),
                      invite: !state.ringTurned,
                      onRelease: state.markRingTurned,
                      child: state.routines.isEmpty && !day.done ? null : _Middle(day: day, paused: paused, isToday: date == today),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // At the bottom of the screen when there is room, near the thumb.
          SliverLayoutBuilder(
            builder: (context, room) => SliverToBoxAdapter(
              child: Container(
                constraints: BoxConstraints(
                  minHeight: math.max(0, room.viewportMainAxisExtent - room.precedingScrollExtent),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: FadeTransition(
                  opacity: shown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...body,
                      if (state.routines.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 18, bottom: 16),
                          child: Center(
                            child: NewRoutineButton(key: const Key('week.newRoutine'), onPressed: () => _new(weekday)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
    );
  }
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
    Widget minutes(int count, String word, {Color? color}) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$count', style: StillsetFonts.heading(60, color: color)),
            Text(word, style: small),
          ],
        );
    // The minutes done are in colour and say so, those to do are white.
    if (day.done) {
      return minutes(day.minutesDone, l.minutesDoneWord(day.minutesDone), color: StillsetColors.work);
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
    return minutes((seconds / 60).ceil(), l.minutesWord);
  }
}

/// The day being looked at, under the ring: what there is to do, and "Inizia"
/// when it is today.
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.isToday,
    required this.past,
    required this.paused,
    required this.oneOff,
    required this.onStart,
    required this.change,
  });

  final _Day day;
  final bool isToday;
  final bool past;
  final bool paused;
  final bool oneOff;
  final VoidCallback onStart;

  /// The way to the day's routines; null when there are none to choose from.
  final _Change? change;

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
    final button = switch ((isToday, day.done)) {
      (true, true) => null,
      (true, _) => day.sessions.isEmpty
          ? null
          // Only the sign, as in the workout: the room is for the names.
          : Tooltip(
              message: l.start,
              child: FilledButton(
                key: const Key('week.start'),
                onPressed: onStart,
                style: FilledButton.styleFrom(
                  fixedSize: const Size.square(52),
                  minimumSize: const Size.square(52),
                  padding: EdgeInsets.zero,
                  shape: const CircleBorder(),
                ),
                child: const Icon(Icons.play_arrow_rounded, size: 30),
              ),
            ),
      _ => null,
    };
    final empty = names.isEmpty && !day.done;
    final details = TextSpan(
      children: day.done
          // The minutes are in the ring.
          ? [
              TextSpan(text: l.done, style: TextStyle(color: StillsetColors.work)),
              TextSpan(text: ' · ${fmt.exercises(day.logs.fold(0, (n, log) => n + log.completedExercises))}'),
            ]
          : names.isEmpty
              ? [TextSpan(text: l.nothingPlanned)]
              : [
                  TextSpan(text: fmt.exercises(routines.fold(0, (n, r) => n + r.exercises.length))),
                  // The minutes of a single workout are already in the ring.
                  if (many)
                    TextSpan(
                      text: ' · ${fmt.minutes(routines.fold(Duration.zero, (d, r) => d + r.estimatedDuration(sides)))}',
                    ),
                  if (reminder != null) ...[
                    const TextSpan(text: ' · '),
                    // In one piece, so that the bell never stays without its time.
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(
                          Icons.notifications_rounded,
                          size: 14,
                          color: StillsetColors.textSecondary,
                          semanticLabel: l.reminderRemindAt,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          TimeOfDay(hour: reminder ~/ 60, minute: reminder % 60).format(context),
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(fontSize: 14, height: 1.3, color: StillsetColors.textSecondary),
                        ),
                      ]),
                    ),
                  ],
                ],
    );
    final then = many && day.next < day.sessions.length - 1 ? day.sessions[day.next + 1] : null;
    return _DayBox(
      trailing: paused
          ? l.pausedTag
          : oneOff && !day.done
              ? l.thisWeekOnlyTag
              : many
                  ? l.sessionOf(day.next + 1, day.sessions.length)
                  : null,
      trailingColor: paused || oneOff ? StillsetColors.rest : StillsetColors.textTertiary,
      details: details,
      change: change,
      button: change != null && empty ? _Add(change!) : button,
      below: [
        if (then != null)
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
        if (then != null)
          _OneLine(Text(names.isEmpty ? l.restDay : names, style: StillsetFonts.heading(names.length > 17 ? 18 : 23)))
        else
          Text(
            names.isEmpty ? l.restDay : names,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: StillsetFonts.heading(switch (names.length) { > 34 => 16, > 17 => 18, _ => 23 }),
          ),
      ],
    );
  }
}

/// Over the ring: the day chosen and what the ring is for, or the way back to
/// today.
class _Above extends StatelessWidget {
  const _Above({required this.date, required this.isToday, required this.roomy, required this.onToday});

  final DateTime date;
  final bool isToday;

  /// With room for the day in large, and over it "Oggi" or the way back to it.
  /// On short phones the way back takes the place of the line below.
  final bool roomy;
  final VoidCallback onToday;

  static const _back = 40.0;

  /// The height it takes beyond the one of short phones.
  static const more = _back + 20;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final name = '${Fmt.of(context).weekday(date.weekday)} ${date.day}';
    final toToday = isToday
        ? null
        : Center(child: TextButton(key: const Key('week.today'), onPressed: onToday, child: Text(l.backToToday)));
    return Column(
      children: [
        // Always there, so that the day below stays still.
        if (roomy)
          SizedBox(
            height: _back,
            child: toToday ??
                Center(
                  child: _OneLine(Text(
                    l.today,
                    style: StillsetFonts.weight(TextStyle(fontSize: 17, color: StillsetColors.work), FontWeight.w600),
                  )),
                ),
          ),
        _OneLine(Text(
          isToday && !roomy ? '${l.today}, $name' : '${name[0].toUpperCase()}${name.substring(1)}',
          style: StillsetFonts.heading(roomy ? 42 : 26).copyWith(height: 1.15),
        )),
        SizedBox(
          height: 48,
          child: toToday != null && !roomy
              ? toToday
              : Center(
                  child: _OneLine(Text(
                    l.turnForDays,
                    style: TextStyle(fontSize: 15, color: StillsetColors.textSecondary),
                  )),
                ),
        ),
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

/// The card under the ring.
class _DayBox extends StatelessWidget {
  const _DayBox({
    super.key,
    required this.children,
    this.details,
    this.trailing,
    this.trailingColor,
    this.button,
    this.change,
    this.below = const [],
  });

  /// Over the name.
  final String? trailing;
  final Color? trailingColor;
  final List<Widget> children;

  /// Under the name, on one line.
  final InlineSpan? details;
  final Widget? button;

  /// A tap anywhere but on the button; null when there is nothing to change.
  final _Change? change;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final large = MediaQuery.textScalerOf(context).scale(10) >= 14;
    final details = switch (this.details) {
      final d? => Text.rich(d, style: TextStyle(fontSize: 14, height: 1.3, color: StillsetColors.textSecondary)),
      null => null,
    };
    final card = SurfaceCard(
      key: const Key('week.edit'),
      onTap: change?.onTap,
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
                    if (trailing case final t?) ...[
                      _OneLine(Text(t, style: TextStyle(fontSize: 13, color: trailingColor))),
                      const SizedBox(height: 5),
                    ],
                    ...children,
                    if (details != null) ...[const SizedBox(height: 4), _OneLine(details)],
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
    return switch (change) {
      final c? => Semantics(container: true, button: true, onTapHint: c.label, child: card),
      null => card,
    };
  }
}

/// Today during a pause; the way out of it is under the ring.
class _PausedCard extends StatelessWidget {
  const _PausedCard({required this.change});

  final _Change? change;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _DayBox(
      key: const Key('week.paused'),
      change: change,
      children: [
        Text(l.pausedNow, style: StillsetFonts.heading(23, color: StillsetColors.rest)),
        const SizedBox(height: 4),
        Text(l.pausedNote, style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
      ],
    );
  }
}

/// Under the ring, only when it happens: a workout left behind can be taken up
/// today, or today's own can come back. It offers, and does not blame.
class _LeftBehind extends StatelessWidget {
  const _LeftBehind({required this.title, required this.insteadOf, required this.action, required this.onPressed});

  final String title;

  /// The names of today's own routines; empty on a rest day.
  final String insteadOf;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: SurfaceCard(
        key: const Key('week.leftBehind'),
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: StillsetFonts.weight(const TextStyle(fontSize: 15), FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    insteadOf.isEmpty ? l.onlyToday : l.todayInsteadOf(insteadOf),
                    style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            TextButton(key: const Key('week.resumeOther'), onPressed: onPressed, child: Text(action)),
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

/// The way to change what a day holds, with what a screen reader says of it.
typedef _Change = ({String label, VoidCallback onTap});

/// On a day with nothing to do, in the place of the button to start: the card
/// alone would not say that it can have something.
class _Add extends StatelessWidget {
  const _Add(this.change);

  final _Change change;

  @override
  Widget build(BuildContext context) => IconButton.outlined(
        tooltip: change.label,
        onPressed: change.onTap,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(52),
          foregroundColor: StillsetColors.textPrimary,
          side: BorderSide(color: StillsetColors.textTertiary),
        ),
        icon: const Icon(Icons.add_rounded, size: 26),
      );
}
