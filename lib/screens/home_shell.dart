import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../history/history_stats.dart';
import '../models/app_language.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/guide_veil.dart';
import '../widgets/format.dart';
import '../workout/notification_taps.dart' show goesOnFromNotification;
import '../workout/reminders.dart';
import '../workout/rest_alerts.dart';
import '../workout/workout_engine.dart';
import 'history_screen.dart';
import 'player_screen.dart';
import 'profile_screen.dart';
import 'routines_screen.dart';
import 'week_recap_screen.dart';
import 'week_screen.dart';

/// The four tabs: Settimana, Routine, Storico, Profilo. On the first visit of
/// a new week it shows the recap of the week before.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.profile,
    required this.onProfileChanged,
    required this.language,
    required this.onLanguageChanged,
    this.clock = DateTime.now,
    this.reminders,
    this.alerts,
  });

  final Profile profile;
  final ValueChanged<Profile> onProfileChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  /// Replaced in tests.
  final DateTime Function() clock;

  /// "Ricordamelo alle" notifications; null uses the phone's.
  final WorkoutReminders? reminders;

  /// The workout's notifications; null uses the phone's.
  final RestAlerts? alerts;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  late final WorkoutReminders _reminders = widget.reminders ?? LocalWorkoutReminders();
  AppState? _state;
  FirstRunGuide? _guide;
  List<PlannedReminder>? _scheduled;
  String? _scheduledLanguage;
  Color? _scheduledColor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppScope.of(context);
    if (!identical(state, _state)) {
      _state?.removeListener(_syncReminders);
      _state = state
        ..addListener(_syncReminders)
        ..addListener(_followGuide);
    }
    _syncReminders();
    final guide = GuideScope.maybeOf(context);
    if (!identical(guide, _guide)) {
      _guide?.removeListener(_followGuide);
      _guide = guide?..addListener(_followGuide);
      _followGuide();
    }
  }

  /// Moves to Settimana once the first routine is saved. Someone who already
  /// has routines (imported, restored), a planned week or a workout needs no
  /// guide.
  void _followGuide() {
    final guide = _guide;
    final state = _state;
    final step = guide?.step;
    if (guide == null || state == null || step == null) return;
    final planned = [for (var d = 1; d <= 7; d++) state.weekPlan.forWeekday(d)].any((p) => !p.isRest);
    if (state.sessions.isNotEmpty ||
        step == GuideStep.today && state.routines.isNotEmpty ||
        step.index < GuideStep.start.index && planned) {
      WidgetsBinding.instance.addPostFrameCallback((_) => guide.finish());
      return;
    }
    if (step == GuideStep.assignSave && _tab != 0 && mounted) setState(() => _tab = 0);
  }

  @override
  void dispose() {
    _reminders.onStart = null;
    _guide?.removeListener(_followGuide);
    _state
      ?..removeListener(_syncReminders)
      ..removeListener(_followGuide);
    super.dispose();
  }

  @override
  void didUpdateWidget(HomeShell old) {
    super.didUpdateWidget(old);
    _syncReminders();
  }

  /// Schedules the next week's reminders again when the plan, the history,
  /// the language or the colours change.
  void _syncReminders() {
    final state = _state;
    if (state == null || !mounted) return;
    final l10n = context.l10n;
    final next = upcomingReminders(
      plan: state.weekPlan,
      sessions: state.sessions,
      routineName: (id) => state.routineById(id)?.name,
      now: widget.clock(),
    );
    final language = l10n.localeName;
    final color = notificationColor;
    if (listEquals(next, _scheduled) && language == _scheduledLanguage && color == _scheduledColor) return;
    _scheduled = next;
    _scheduledLanguage = language;
    _scheduledColor = color;
    _reminders.sync(next, l10n);
  }

  @override
  void initState() {
    super.initState();
    _reminders.onStart = _startFromReminder;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (await _maybeResume()) return;
      if (await _reminders.takeStart() case final day?) return _startFromReminder(day);
      await _maybeShowRecap();
    });
  }

  /// "Inizia" on a reminder. One of another day, tapped late, only opens the
  /// app on today.
  void _startFromReminder(DateTime day) {
    if (!mounted) return;
    setState(() => _tab = 0);
    if (!DateUtils.isSameDay(day, widget.clock())) return;
    // The day's card asks where to start again from: nothing starts by itself.
    if (AppScope.of(context).resume(day)?.asks ?? false) return;
    startPlannedWorkout(context, day: day, units: widget.profile.units);
  }

  /// How long a set may wait for "Fatto", in a workout that goes on from its
  /// notification, before the app asks what to do with it.
  static const _stillTraining = Duration(minutes: 15);

  /// The workout in [json] where it is now, if it was going on from its
  /// notification while the app was closed; null to ask.
  WorkoutEngine? _goingOn(Map<String, Object?> json) {
    if (!goesOnFromNotification(json)) return null;
    final now = widget.clock();
    final engine = WorkoutEngine.fromJson(json, running: true)..tick(now);
    if (engine.isFinished) return engine;
    final waits = engine.remaining(now) == null && now.difference(engine.stepStartedAt) > _stillTraining;
    return engine.isPaused || waits ? null : engine;
  }

  /// A workout still running when the app was closed: resume it, save it as
  /// it was, or throw it away. True when the person went back to it.
  Future<bool> _maybeResume() async {
    if (!mounted) return false;
    final state = AppScope.of(context);
    final json = state.pendingWorkout;
    if (json == null) return false;
    // Its notifications belong to the closed app: from here on the screen
    // decides.
    final alerts = widget.alerts ?? LocalRestAlerts();
    unawaited(alerts.prepare().then((_) => alerts.cancelAll()));
    final WorkoutEngine? goingOn;
    final WorkoutEngine engine;
    try {
      goingOn = _goingOn(json);
      engine = WorkoutEngine.fromJson(json);
    } catch (_) {
      await state.saveActiveWorkout(null);
      return false;
    }
    if (!mounted) return false;
    if (goingOn != null) {
      state.pendingWorkout = null;
      await resumeWorkout(context, engine: goingOn, units: widget.profile.units, alerts: alerts, clock: widget.clock);
      return true;
    }
    final l = context.l10n;
    final choice = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        key: const Key('resume.dialog'),
        backgroundColor: StillsetColors.surface,
        title: Text(l.resumeTitle),
        content: Text(l.resumeBody(engine.title)),
        actionsOverflowDirection: VerticalDirection.up,
        actions: [
          TextButton(
            key: const Key('resume.discard'),
            onPressed: () => Navigator.pop(context, 'discard'),
            style: TextButton.styleFrom(foregroundColor: StillsetColors.danger),
            child: Text(l.discardSession),
          ),
          TextButton(
            key: const Key('resume.save'),
            onPressed: () => Navigator.pop(context, 'save'),
            child: Text(l.saveAndEnd),
          ),
          FilledButton(
            key: const Key('resume.continue'),
            onPressed: () => Navigator.pop(context, 'resume'),
            child: Text(l.resumeContinue),
          ),
        ],
      ),
    );
    if (!mounted) return false;
    switch (choice) {
      case 'resume':
        state.pendingWorkout = null;
        await resumeWorkout(context, engine: engine, units: widget.profile.units, alerts: alerts, clock: widget.clock);
        return true;
      case 'save':
        // Ends where it stopped, not now: the time away is not workout time.
        final log = engine.finish(WorkoutEngine.savedAt(json), id: AppState.newId('session'));
        await state.saveActiveWorkout(null);
        if (log.sets.isNotEmpty) await state.saveSession(log, replaces: engine.earlier?.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.resumeSaved)));
        }
      default:
        await state.saveActiveWorkout(null);
    }
    return false;
  }

  /// Once a week, the first time the app opens, the recap of the week just
  /// ended, if it had any workout.
  Future<void> _maybeShowRecap() async {
    if (!mounted) return;
    final state = AppScope.of(context);
    final lastWeek = weekStart(widget.clock()).subtract(const Duration(days: 7));
    if (state.lastRecapWeek == lastWeek) return;
    final summary = HistoryStats(state.sessions, plan: state.weekPlan).week(lastWeek);
    if (summary.sessions.isEmpty) return;
    await state.markRecapShown(lastWeek);
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (context) => WeekRecapScreen(
        summary: summary,
        units: widget.profile.units,
        onSeeNewWeek: () {
          Navigator.of(context).pop();
          setState(() => _tab = 0);
        },
      ),
    ));
  }

  @override
  Widget build(BuildContext context) => GuideVeil(active: GuideScope.running(context), child: _screen(context));

  Widget _screen(BuildContext context) {
    final pages = [
      WeekScreen(units: widget.profile.units),
      RoutinesScreen(units: widget.profile.units),
      HistoryScreen(units: widget.profile.units),
      ProfileScreen(
        profile: widget.profile,
        onProfileChanged: widget.onProfileChanged,
        language: widget.language,
        onLanguageChanged: widget.onLanguageChanged,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.calendar_view_week_outlined), label: context.l10n.tabWeek),
          NavigationDestination(icon: const Icon(Icons.list_rounded), label: context.l10n.tabRoutines),
          NavigationDestination(icon: const Icon(Icons.bar_chart_rounded), label: context.l10n.tabHistory),
          NavigationDestination(icon: const Icon(Icons.person_outline_rounded), label: context.l10n.tabProfile),
        ],
      ),
    );
  }
}
