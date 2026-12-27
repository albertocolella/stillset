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
import '../workout/resume.dart';
import '../workout/session_log.dart';
import 'assign_day_screen.dart';
import 'pause_screen.dart';
import 'player_screen.dart';
import '../widgets/whole_words.dart';

/// The Settimana tab: today's workout at the top, then the seven days of this
/// week. Tapping a day changes what it holds.
class WeekScreen extends StatelessWidget {
  const WeekScreen({super.key, required this.units, this.today});

  final UnitSystem units;

  /// Fixed in tests; the real date otherwise.
  final DateTime? today;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final now = today ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    final monday = day.subtract(Duration(days: day.weekday - 1));
    final (sessions, nextIndex) = _sessionsOf(state, day);
    final pause = state.weekPlan.pauseFrom(day);
    final paused = pause != null && pause.covers(day);
    final resume = state.resume(day);
    // Nothing to pause without a weekly plan, nor during the first steps.
    final canPause = !paused &&
        !GuideScope.running(context) &&
        [for (var d = 1; d <= 7; d++) state.weekPlan.forWeekday(d)].any((p) => !p.isRest);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      // All seven days are built even on a short screen: at the weekend the
      // first-launch guide has to find today below the fold to scroll to it.
      scrollCacheExtent: const ScrollCacheExtent.viewport(4),
      children: [
        Row(
          children: [
            Expanded(child: Text(l.weekTitle, style: StillsetFonts.heading(32))),
            if (ProScope.of(context).unlocked) const ProBadge(key: Key('week.proBadge')),
          ],
        ),
        const SizedBox(height: 4),
        Text(fmt.date(day).toUpperCase(), style: StillsetFonts.label()),
        const SizedBox(height: 18),
        if (paused)
          _PausedCard(pause: pause, onResume: () => state.endPause(now))
        else if (resume != null && resume.asks)
          _ResumeCard(day: day, resume: resume, onChosen: (missed) => state.resumeFrom(missed, now: now))
        else
          _TodayCard(
            sessions: sessions,
            nextIndex: nextIndex,
            onStart: (session) => _startSession(context, session, day: day, units: units),
            missed: resume?.missed.last,
            onResume: (missed) => state.resumeFrom(missed, now: now),
          ),
        if (state.backupReminderDue(now)) ...[
          const SizedBox(height: 12),
          _BackupReminder(now: now),
        ],
        const SizedBox(height: 26),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 2,
          children: [
            SectionLabel(l.thisWeek),
            Text(l.tapToChange, style: const TextStyle(fontSize: 12, color: StillsetColors.textTertiary)),
          ],
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < 7; i++)
          _DayRow(
            date: monday.add(Duration(days: i)),
            isToday: i == day.weekday - 1,
            units: units,
          ),
        if (canPause)
          pause == null
              ? _QuietButton(
                  key: const Key('week.pause'),
                  label: l.pauseStart,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => PauseScreen(now: now)),
                  ),
                )
              : _QuietButton(
                  key: const Key('week.callOffPause'),
                  label: l.pauseCallOff,
                  onPressed: () => state.endPause(now),
                ),
      ],
    );
  }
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

/// Today during a pause: when training starts again.
class _PausedCard extends StatelessWidget {
  const _PausedCard({required this.pause, required this.onResume});

  final Pause pause;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SurfaceCard(
      key: const Key('week.paused'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.today.toUpperCase(), style: StillsetFonts.label()),
          const SizedBox(height: 8),
          Text(l.pausedNow, style: StillsetFonts.heading(28, color: StillsetColors.rest)),
          const SizedBox(height: 6),
          Text(l.pausedBack(Fmt.of(context).date(pause.back)),
              style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
          _QuietButton(key: const Key('week.endPause'), label: l.pauseEnd, onPressed: onResume),
        ],
      ),
    );
  }
}

/// "Da dove riprendi?", after a pause or more than one workout missed: from
/// today's, or from one left behind. No answer stands out from the others.
class _ResumeCard extends StatelessWidget {
  const _ResumeCard({required this.day, required this.resume, required this.onChosen});

  final DateTime day;
  final Resume resume;

  /// Null for today's own workout.
  final ValueChanged<MissedDay?> onChosen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final today = state.planNames(state.weekPlan.forDate(day));
    return SurfaceCard(
      key: const Key('week.resume'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.today.toUpperCase(), style: StillsetFonts.label()),
          const SizedBox(height: 8),
          Text(l.resumeQuestion, style: StillsetFonts.heading(28)),
          const SizedBox(height: 14),
          _choice(const Key('week.resume.today'), today.isEmpty ? l.restDay : today, fmt.midSentence(l.today),
              StillsetColors.work, () => onChosen(null)),
          for (final m in resume.missed)
            if (state.planNames(m.plan) case final names when names.isNotEmpty)
              _choice(Key('week.resume.${m.date.day}'), names, fmt.midSentence(fmt.dayShort(m.date)),
                  StillsetColors.textSecondary, () => onChosen(m)),
        ],
      ),
    );
  }

  Widget _choice(Key key, String names, String when, Color whenColor, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: StillsetColors.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: StillsetColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: MergeSemantics(
            child: Semantics(
              button: true,
              child: InkWell(
                key: key,
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(names, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      ),
                      const SizedBox(width: 12),
                      Text(when, style: TextStyle(fontSize: 13, color: whenColor)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}

/// A centred line that can be tapped, for what should not stand out.
class _QuietButton extends StatelessWidget {
  const _QuietButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Center(
          child: TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(foregroundColor: StillsetColors.textSecondary),
            child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14)),
          ),
        ),
      );
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({
    required this.sessions,
    required this.nextIndex,
    required this.onStart,
    required this.missed,
    required this.onResume,
  });

  /// Today's sessions, each one or more linked routines.
  final List<List<Routine>> sessions;

  /// The first session not done yet today; equal to the length when all are.
  final int nextIndex;
  final void Function(List<Routine> session) onStart;

  /// The one workout left behind, if any.
  final MissedDay? missed;
  final ValueChanged<MissedDay> onResume;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final left = missed == null ? '' : AppScope.of(context).planNames(missed!.plan);
    final resume = left.isEmpty
        ? null
        : _QuietButton(
            key: const Key('week.resumeOther'),
            label: l.resumeOr(left),
            onPressed: () => onResume(missed!),
          );
    if (sessions.isEmpty) {
      return SurfaceCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.today.toUpperCase(), style: StillsetFonts.label()),
            const SizedBox(height: 8),
            Text(l.restDay, style: StillsetFonts.heading(28)),
            const SizedBox(height: 6),
            Text(l.nothingPlanned,
                style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
            ?resume,
          ],
        ),
      );
    }
    if (nextIndex >= sessions.length) {
      return SurfaceCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.today.toUpperCase(), style: StillsetFonts.label()),
            const SizedBox(height: 8),
            Text(l.allDone, style: StillsetFonts.heading(28, color: StillsetColors.work)),
            const SizedBox(height: 6),
            Text(sessions.map((s) => s.map((r) => r.name).join(' + ')).join(' · '),
                style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
          ],
        ),
      );
    }
    final first = sessions[nextIndex];
    final exercises = first.fold<int>(0, (n, r) => n + r.exercises.length);
    final duration = first.fold<Duration>(Duration.zero, (d, r) => d + r.estimatedDuration(AppScope.of(context).workoutPrefs.sides));
    return SurfaceCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l.today.toUpperCase(), style: StillsetFonts.label()),
              const Spacer(),
              if (sessions.length > 1)
                Text(l.sessionOf(nextIndex + 1, sessions.length), style: StillsetFonts.label(color: StillsetColors.textTertiary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(first.map((r) => r.name).join(' + '), style: StillsetFonts.heading(28)),
          const SizedBox(height: 6),
          Text('${fmt.exercises(exercises)} · ${fmt.minutes(duration)}',
              style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
          const SizedBox(height: 18),
          GuideHalo(
            step: GuideStep.start,
            radius: 30,
            reveal: true,
            child: GradientButton(key: const Key('week.start'), label: l.start, onPressed: () => onStart(first)),
          ),
          ?resume,
          if (nextIndex < sessions.length - 1) ...[
            const SizedBox(height: 12),
            for (final next in sessions.skip(nextIndex + 1))
              Text(
                l.thenSession(
                  next.map((r) => r.name).join(' + '),
                  fmt.exercises(next.fold<int>(0, (n, r) => n + r.exercises.length)),
                ),
                style: const TextStyle(fontSize: 13, color: StillsetColors.textTertiary),
              ),
          ],
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.date, required this.isToday, required this.units});

  final DateTime date;
  final bool isToday;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final state = AppScope.of(context);
    final plan = state.weekPlan.forDate(date);
    final names = state.planNames(plan);
    final rest = names.isEmpty;
    final paused = !rest && state.weekPlan.pauseOn(date) != null;
    final oneOff = state.weekPlan.hasOverride(date);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GuideHalo(
        step: GuideStep.today,
        // Still the way back in for someone who left before the day had
        // its routine. Another day will do: today may be for rest.
        through: GuideStep.assignSave,
        lights: isToday,
        reveal: true,
        child: SurfaceCard(
        key: Key('week.day.${date.weekday}'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        borderColor: isToday && !GuideScope.running(context) ? StillsetColors.work : null,
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => AssignDayScreen(date: date, units: units),
        )),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Column(
                children: [
                  WholeWords(fmt.weekdayShort(date),
                      style: StillsetFonts.label(color: isToday ? StillsetColors.work : null)),
                  Text('${date.day}', style: StillsetFonts.heading(20)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    rest ? l.restDay : names,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: rest ? FontWeight.w400 : FontWeight.w600,
                      color: rest || paused ? StillsetColors.textTertiary : StillsetColors.textPrimary,
                    ),
                  ),
                  if (paused || oneOff)
                    Text(paused ? l.pausedTag : l.thisWeekOnlyTag,
                        style: TextStyle(fontSize: 12, color: StillsetColors.rest)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
          ],
        ),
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
                style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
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
