import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../history/history_stats.dart';
import '../models/app_language.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/format.dart';
import '../workout/reminders.dart';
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
  });

  final Profile profile;
  final ValueChanged<Profile> onProfileChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  /// Replaced in tests.
  final DateTime Function() clock;

  /// "Ricordamelo alle" notifications; null uses the phone's.
  final WorkoutReminders? reminders;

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
      final step = guide?.step;
      if (guide != null && step != null) {
        // Reopened halfway, away from the screen it was on: back to the
        // last place on these tabs.
        final back = switch (step) {
          GuideStep.newRoutine || GuideStep.today || GuideStep.start => step,
          _ when step.index < GuideStep.today.index && state.routines.isEmpty => GuideStep.newRoutine,
          _ => GuideStep.today,
        };
        if (back != step) guide.resume(back);
        // The guide starts on the Routine tab.
        if (back == GuideStep.newRoutine) _tab = 1;
      }
      _followGuide();
    }
  }

  /// Moves to Settimana once the first routine is saved. Someone who already
  /// has routines (imported, restored) or has trained needs no guide.
  void _followGuide() {
    final guide = _guide;
    final state = _state;
    if (guide == null || state == null || guide.step == null) return;
    if (state.sessions.isNotEmpty || guide.step == GuideStep.newRoutine && state.routines.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => guide.finish());
      return;
    }
    if (guide.step == GuideStep.today && _tab != 0 && mounted) setState(() => _tab = 0);
  }

  @override
  void dispose() {
    _guide?.removeListener(_followGuide);
    _state
      ?..removeListener(_syncReminders)
      ..removeListener(_followGuide);
    super.dispose();
  }

  /// Schedules the next week's reminders again when the plan, the history
  /// or the language changes.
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
    if (listEquals(next, _scheduled) && language == _scheduledLanguage) return;
    _scheduled = next;
    _scheduledLanguage = language;
    _reminders.sync(next, l10n);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (await _maybeResume()) return;
      await _maybeShowRecap();
    });
  }

  /// A workout still running when the app was closed: resume it, save it as
  /// it was, or throw it away. True when the person went back to it.
  Future<bool> _maybeResume() async {
    if (!mounted) return false;
    final state = AppScope.of(context);
    final json = state.pendingWorkout;
    if (json == null) return false;
    final WorkoutEngine engine;
    try {
      engine = WorkoutEngine.fromJson(json);
    } catch (_) {
      await state.saveActiveWorkout(null);
      return false;
    }
    if (!mounted) return false;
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
        await resumeWorkout(context, engine: engine, units: widget.profile.units);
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
  Widget build(BuildContext context) {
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
