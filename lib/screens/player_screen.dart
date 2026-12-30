import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../data/app_state.dart';
import '../widgets/sides.dart';
import '../models/sides.dart';
import '../l10n/side_names.dart';
import '../l10n/verb_names.dart';
import '../models/exercise.dart';
import '../models/exercise_tempo.dart';
import '../models/profile.dart';
import '../models/ring_verb.dart';
import '../models/routine.dart';
import '../models/workout_prefs.dart';
import '../theme/stillset_theme.dart';
import '../l10n/app_localizations.dart';
import '../widgets/above_ring.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';
import '../widgets/exercise_drawing.dart';
import '../widgets/exercise_menu.dart';
import '../widgets/exercise_photo.dart';
import '../widgets/exercise_placeholder.dart';
import '../widgets/format.dart';
import '../widgets/home_tabs.dart';
import '../widgets/routine_changes_card.dart';
import '../widgets/step_button.dart';
import '../widgets/turn_ring.dart';
import '../widgets/type_number.dart';
import '../widgets/workout_visuals.dart';
import '../workout/beeper.dart';
import '../workout/calories.dart';
import '../workout/alert_permissions.dart';
import '../workout/notification_taps.dart' show notificationWords;
import '../workout/rest_alerts.dart';
import '../workout/routine_changes.dart';
import '../workout/session_log.dart';
import '../workout/workout_engine.dart';
import '../workout/workout_taps.dart';
import 'alerts_intro_screen.dart';
import 'edit_profile_screen.dart';
import 'alternatives_sheet.dart';
import 'exercise_detail_screen.dart';
import '../widgets/whole_words.dart';

/// Opens the workout screen for [routines] run as one session.
Future<void> startWorkout(
  BuildContext context, {
  required List<Routine> routines,
  required UnitSystem units,
  RestAlerts? alerts,
}) {
  final playable = [
    for (final r in routines)
      if (r.exercises.isNotEmpty) r,
  ];
  if (playable.isEmpty) return Future.value();
  // One workout at a time: a minimized one opens again instead.
  final running = _PlayerScreenState._current;
  if (running != null) {
    running._expand();
    return Future.value();
  }
  final startDelay = AppScope.of(context).workoutPrefs.startDelay;
  return Navigator.of(context, rootNavigator: true).push(
    playerRoute(
      (_) => PlayerScreen(
        routines: playable,
        units: units,
        alerts: alerts ?? LocalRestAlerts(),
        beeper: AudioBeeper(),
        startDelay: startDelay,
      ),
    ),
  );
}

/// The workout screen's route. Not opaque: minimized, the workout shrinks to
/// a bar and the tabs underneath stay in view and in use.
Route<void> playerRoute(WidgetBuilder builder) => _PlayerRoute(builder);

class _PlayerRoute extends PageRouteBuilder<void> {
  _PlayerRoute(WidgetBuilder builder)
      : super(
          opaque: false,
          pageBuilder: (context, _, _) => builder(context),
          transitionsBuilder: (context, animation, _, child) => SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        );

  /// No barrier: open, the workout covers the screen anyway; minimized,
  /// touches outside the bar reach the screens underneath.
  @override
  Widget buildModalBarrier() => const SizedBox.shrink();
}

/// Opens the workout screen on a session saved when the app was closed. It
/// starts paused where it stopped.
Future<void> resumeWorkout(
  BuildContext context, {
  required WorkoutEngine engine,
  required UnitSystem units,
  required RestAlerts alerts,
  DateTime Function() clock = DateTime.now,
}) =>
    Navigator.of(context, rootNavigator: true).push(
      playerRoute(
        (_) => PlayerScreen(
          routines: engine.routines,
          restored: engine,
          units: units,
          alerts: alerts,
          beeper: AudioBeeper(),
          clock: clock,
        ),
      ),
    );

/// The guided workout: one set at a time, timers that move on by
/// themselves, "Fatto" for rep sets, pause and stop always at hand.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({
    super.key,
    required this.routines,
    required this.units,
    required this.alerts,
    this.beeper = const SilentBeeper(),
    this.alertPermissions = const LocalAlertPermissions(),
    this.restored,
    this.clock = DateTime.now,
    this.earlier,
    this.earlierChanges = const [],
    this.earlierSwaps = const [],
    this.roundOffset = 0,
    this.startDelay,
  });

  final List<Routine> routines;
  final UnitSystem units;
  final RestAlerts alerts;
  final Beeper beeper;
  final AlertPermissions alertPermissions;

  /// A session brought back after the app was closed; [routines] is ignored.
  final WorkoutEngine? restored;

  /// Replaced in tests.
  final DateTime Function() clock;

  /// For an extra round asked for at the end: the workout saved so far, what
  /// was changed in it and the rounds it had.
  final SessionLog? earlier;
  final List<ChangedSet> earlierChanges;

  /// The exercises swapped in it.
  final List<SwappedExercise> earlierSwaps;
  final int roundOffset;

  /// For a new workout, the time before the first set. It is spent on the
  /// lead-in: a dark screen where a blue ring fills, then the workout fades
  /// in. It takes the place of the first "Pronto"; zero starts at once.
  final Duration? startDelay;

  /// From the bars at the top to the ring, with the phone's usual text size.
  static const _headHeight = 122.0;

  /// From the top of the screen, below the phone's bar, to the ring. The
  /// other screens have theirs in the same place.
  static double ringTop(double textScale) => 74 + _headHeight * textScale;

  /// Whether the workout is shrunk to its bar: the tabs leave it room.
  static ValueListenable<bool> get minimized => _minimizedNow;
  static final _minimizedNow = ValueNotifier(false);

  /// How tall that bar is.
  static double miniHeight(BuildContext context) =>
      26 + MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _PlayerScreenState._maxTextScale).scale(54);

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> with TickerProviderStateMixin {
  /// Null when the workout is not a new one.
  late final Duration? _startDelay =
      widget.restored == null && widget.earlier == null ? widget.startDelay : null;

  /// Not when the phone asks for no animations: a plain "Pronto" of the same
  /// length opens the workout instead.
  late final bool _withIntro = (_startDelay ?? Duration.zero) > Duration.zero &&
      !WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations;

  late final WorkoutEngine _engine =
      widget.restored ??
      WorkoutEngine(
        routines: widget.routines,
        now: widget.clock(),
        earlier: widget.earlier,
        earlierChanges: widget.earlierChanges,
        earlierSwaps: widget.earlierSwaps,
        roundOffset: widget.roundOffset,
        // Read once: the engine is made before the screen can depend on it.
        sidePrefs: context.getInheritedWidgetOfExactType<AppScope>()?.notifier?.workoutPrefs.sides ?? const SidePrefs(),
        firstReady: _withIntro ? Duration.zero : _startDelay,
      );

  /// The lead-in: the blue ring fills, the workout fades in within the start
  /// delay (in 1 s, less when the delay is short), then the ring empties and
  /// the first set starts. The workout stands still meanwhile.
  late final _intro = AnimationController(vsync: this, duration: (_startDelay ?? Duration.zero) + _introDrain);
  static const _introDrain = Duration(milliseconds: 500);
  late final double _introShown = 1 - _introDrain.inMilliseconds / _intro.duration!.inMilliseconds;
  late final double _introFilled = () {
    final delay = _startDelay!.inMilliseconds;
    final fade = delay >= 3000 ? 1000 : delay / 3;
    return (delay - fade) / _intro.duration!.inMilliseconds;
  }();

  /// After "Fatto": the ring quickly fills with green and stays full for a
  /// moment, then the workout moves on. The page takes no touches meanwhile,
  /// so a double tap counts one set.
  late final _fill = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
  static const _filled = Interval(0, 0.75, curve: Curves.easeInOut);

  /// In a set with reps the tick comes well after the rest: seen at once, new
  /// people take it for a button that starts the time, and nobody ends a set
  /// sooner. It fades in from 3 s to 5 s, and takes touches only once whole. Its place stays empty, so nothing moves. Kept here, not in the
  /// button: shrinking or locking the screen must not start the wait again.
  late final _tickIn = AnimationController(
    vsync: this,
    duration: _tickWait + _tickFade,
    // The wait stays the same with the phone's animations off.
    animationBehavior: AnimationBehavior.preserve,
  );
  static const _tickWait = Duration(seconds: 3);
  static const _tickFade = Duration(seconds: 2);

  /// How visible the tick is, from 0 to 1.
  late final _tickShown = CurvedAnimation(
    parent: _tickIn,
    curve: Interval(_tickWait.inMilliseconds / (_tickWait + _tickFade).inMilliseconds, 1, curve: Curves.easeIn),
  );

  /// Starts the tick's wait when a set begins. Not when going back to one, or
  /// with a screen reader, where a button that turns up later is easily missed.
  void _awaitTick(int before) {
    final s = _engine.step;
    if (s == null || s.kind != StepKind.work || s.isTimed || _engine.stepIndex == before) return;
    if (_engine.stepIndex < before || MediaQuery.accessibleNavigationOf(context)) {
      _tickIn.value = 1;
    } else {
      _tickIn.forward(from: 0);
    }
  }

  /// Back from elsewhere: the wait stood still meanwhile.
  void _endTickWait() {
    if (_tickIn.isAnimating) _tickIn.value = 1;
  }

  bool get _filling => _fill.isAnimating;

  void _fillThenDone() {
    if (_filling) return;
    if (MediaQuery.disableAnimationsOf(context)) return _act(_engine.done);
    _fill.forward(from: 0);
    setState(() {});
  }

  /// The set counts now, without waiting for the ring.
  void _endFill() {
    if (!_filling) return;
    _fill.stop();
    _setDone();
  }

  void _setDone() {
    _fill.value = 0;
    _act(_engine.done);
  }

  bool get _introRunning => _withIntro && !_intro.isCompleted;
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;
  int? _lastBeepSecond;
  bool _closing = false;
  bool _hidden = false;

  /// Shrunk to a bar above the tabs.
  bool _minimized = false;

  /// The ring, which the side panel lines up with.
  final _ringSide = LayerLink();

  /// The workout running now, if any.
  static _PlayerScreenState? _current;

  void _expand() => _setMinimized(false);

  void _setMinimized(bool on) {
    if (!mounted) return;
    setState(() => _minimized = on);
    PlayerScreen._minimizedNow.value = on;
  }

  bool _wakelock = false;
  DateTime? _lastSaved;

  /// How often the running session is saved while nothing happens, so a
  /// closed app loses at most this much.
  static const _saveEvery = Duration(seconds: 10);

  DateTime get _now => widget.clock();
  AppLocalizations get l => context.l10n;
  Fmt get fmt => Fmt.of(context);

  @override
  void initState() {
    super.initState();
    _current = this;
    if (_withIntro) {
      _engine.pause(_now);
      _intro
        ..addListener(() => setState(() {}))
        ..addStatusListener((status) {
          if (status != AnimationStatus.completed || !mounted) return;
          _act(_engine.resume);
          _awaitTick(-1);
        })
        ..forward();
    }
    _fill
      ..addListener(() => setState(() {}))
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) _setDone();
      });
    _timer = Timer.periodic(const Duration(milliseconds: 200), (_) => _tick());
    _lifecycle = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
    unawaited(widget.alerts.prepare());
    widget.alerts.listen(_onNotificationTap);
    WidgetsBinding.instance.addPostFrameCallback((_) => _save());
  }

  bool _begun = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_begun) {
      _begun = true;
      // A set brought back is already under way; after the lead-in the wait
      // starts with the set.
      if (widget.restored != null) {
        _tickIn.value = 1;
      } else if (!_withIntro) {
        _awaitTick(-1);
      }
    }
    final keepOn = _prefs.keepScreenOn;
    if (keepOn != _wakelock) {
      _wakelock = keepOn;
      unawaited((keepOn ? WakelockPlus.enable() : WakelockPlus.disable()).catchError((_) {}));
    }
  }

  @override
  void dispose() {
    if (identical(_current, this)) {
      _current = null;
      // The tabs can't be built again while this screen is being taken down.
      if (_minimized) {
        WidgetsBinding.instance.addPostFrameCallback((_) => PlayerScreen._minimizedNow.value = _current?._minimized ?? false);
      }
    }
    if (_withIntro) _intro.dispose();
    _fill.dispose();
    _tickShown.dispose();
    _tickIn.dispose();
    _timer?.cancel();
    _lifecycle.dispose();
    if (_wakelock) unawaited(WakelockPlus.disable().catchError((_) {}));
    widget.alerts.stopListening(_onNotificationTap);
    unawaited(widget.alerts.cancelAll());
    unawaited(widget.beeper.dispose());
    super.dispose();
  }

  /// The screen ignores touches except the main button, until the lock is
  /// held down.
  bool _locked = false;

  void _onMain(bool paused, bool isRepWork) {
    if (_filling) return;
    _endTurn();
    if (paused) {
      _act(_engine.resume);
    } else if (isRepWork) {
      if (_prefs.vibration) unawaited(widget.beeper.buzzShort());
      // Minimized there is no ring to fill.
      _minimized ? _act(_engine.done) : _fillThenDone();
    } else {
      _act(_engine.pause);
    }
  }

  Widget _topBar(DateTime now, {required bool locked}) => _TopBar(
        clock: Fmt.clock(_engine.activeTime(now)),
        title: _engine.currentRoutine.name,
        onStop: _askStop,
        onMinimize: () => _setMinimized(true),
        locked: locked,
        onLock: () => setState(() => _locked = true),
        onUnlock: () {
          if (_prefs.vibration) unawaited(widget.beeper.buzzShort());
          setState(() => _locked = false);
        },
      );

  /// While locked: a dimming layer that takes every touch, with the top bar
  /// (to unlock) and the main button on top, in the same places.
  List<Widget> _lockOverlay(DateTime now, bool isRepWork, bool paused) => [
        Positioned.fill(
          child: AbsorbPointer(
            child: ColoredBox(color: StillsetColors.background.withValues(alpha: 0.72)),
          ),
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _topBar(now, locked: true),
                const Spacer(),
                if (_engine.isWarmUpDone)
                  _WarmUpDoneButtons(onStart: _startAfterWarmUp)
                else
                  _Controls(
                    paused: paused,
                    repWork: isRepWork,
                    doneShown: _tickShown,
                    mainOnly: true,
                    onPrevious: () {},
                    onNext: () {},
                    onMain: () => _onMain(paused, isRepWork),
                  ),
              ],
            ),
          ),
        ),
      ];

  void _move(void Function(DateTime now) action) {
    _endTurn();
    _act(action);
  }

  /// After a long press on "next": leaves the routine for the one after it.
  Future<void> _askSkipRoutine() async {
    final resume = _hold();
    final from = _engine.currentRoutineIndex;
    final skip = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.skipRoutineTitle(_engine.currentRoutine.name)),
        content: Text(l.nextUp(_engine.routinesLeft.first.name)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('player.skipRoutine'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.skip),
          ),
        ],
      ),
    );
    if (!mounted || _closing) return;
    // A button of a notification may have gone on meanwhile.
    if (skip == true && _engine.currentRoutineIndex == from) _act(_engine.skipRoutine);
    resume();
  }

  void _startAfterWarmUp() {
    if (_prefs.vibration) unawaited(widget.beeper.buzzShort());
    _act(_engine.startAfterWarmUp);
  }

  /// A finger holds the ring of a running time: the workout stands still, but
  /// it is not "paused".
  bool _turning = false;

  void _startTurn() {
    if (_engine.isPaused) return;
    _act(_engine.pause);
    setState(() => _turning = true);
  }

  void _turnTo(Duration left) {
    // Something else, like a button of a notification, ended the turn.
    if (!_turning && !_engine.isPaused) return;
    if (_prefs.vibration) unawaited(HapticFeedback.selectionClick());
    _act((now) => _engine.setRemaining(left, now));
  }

  void _endTurn() {
    if (!_turning) return;
    _turning = false;
    _act(_engine.resume);
  }

  /// Whether the app was left while a timer ran, so that an alert was due.
  bool _leftDuringTimer = false;

  /// Asks for what the alerts need, once, to someone back from another app
  /// or a dark screen while a timer ran. The workout waits meanwhile.
  Future<void> _offerAlerts() async {
    if (await AlertPermissions.asked()) return;
    final missing = await widget.alertPermissions.missing();
    if (missing.isEmpty || !mounted || _closing || _hidden) return;
    // Once is enough, however it is left.
    unawaited(AlertPermissions.setAsked());
    final resume = _hold();
    await Navigator.of(context).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (context) => AlertsIntroScreen(
        missing: missing,
        permissions: widget.alertPermissions,
        onDone: () => Navigator.of(context).pop(),
      ),
    ));
    if (mounted && !_closing) resume();
  }

  WorkoutPrefs get _prefs => AppScope.of(context).workoutPrefs;

  /// Keeps a copy of the session on disk so it can be resumed if the app is
  /// closed.
  void _save() {
    if (!mounted || _closing || _engine.isFinished) return;
    final now = _now;
    _lastSaved = now;
    // With the words for its notification: if Android closes the app, the
    // buttons go on without it.
    unawaited(AppScope.of(context).saveActiveWorkout({
      ..._engine.toJson(now),
      ...notificationWords(l, {
        for (final se in _engine.exercises) se.exercise.exerciseId: _name(se.exercise),
      }),
    }));
  }

  void _onHide() {
    _endFill();
    _endTurn();
    if (_closing) return;
    _hidden = true;
    _leftDuringTimer = !_engine.isPaused && _engine.remaining(_now) != null;
    _save();
    _showInBackground();
  }

  void _onShow() {
    _hidden = false;
    _endTickWait();
    unawaited(widget.alerts.cancelAll());
    _tick();
    if (_leftDuringTimer && !_closing) unawaited(_offerAlerts());
  }

  /// Everything the phone shows while the app is away: the alerts to come
  /// and the notification of the current step.
  void _showInBackground() {
    if (_engine.isFinished) return;
    unawaited(widget.alerts.schedule(_engine.upcomingAlerts(_now, name: _name), l));
    _showOngoing();
  }

  void _showOngoing() => unawaited(widget.alerts.showOngoing(ongoingWorkout(_engine, _now, l, _name), l));

  int _notificationTaps = 0;

  /// A button on one of the workout's notifications.
  void _onNotificationTap(WorkoutTap tap) {
    _endFill();
    _endTurn();
    _notificationTaps++;
    // The timers may have slept: first what has ended by itself.
    _tick();
    if (!mounted || _closing) return;
    // Left during the lead-in, the workout starts now.
    if (_introRunning && tap.action == WorkoutAction.resume) _intro.value = 1;
    _act((now) => tap.apply(_engine, now), fromNotification: true);
    if (_hidden && !_closing) _showInBackground();
  }

  void _tick() {
    if (!mounted || _closing) return;
    final now = _now;
    final before = _engine.stepIndex;
    _engine.tick(now);
    _awaitTick(before);
    if (_engine.stepIndex != before) {
      _lastBeepSecond = null;
      // A timer ended by itself. In the background the scheduled alerts
      // give the signal instead.
      if (!_hidden) {
        final prefs = _prefs;
        if (prefs.sound) unawaited(widget.beeper.end());
        if (prefs.vibration) unawaited(widget.beeper.buzzLong());
      }
    } else {
      _softCountdown(now);
    }
    if (_engine.isFinished) {
      _finish(save: true);
      return;
    }
    if (_engine.stepIndex != before) {
      _save();
      if (_hidden) _showOngoing();
    } else if (_lastSaved == null || now.difference(_lastSaved!) >= _saveEvery) {
      _save();
    }
    setState(() {});
  }

  /// A beep and a light tap on each of the last three seconds of a countdown
  /// or rest.
  void _softCountdown(DateTime now) {
    final s = _engine.step;
    if (s == null || s.kind == StepKind.work || _engine.isPaused) return;
    final left = _engine.remaining(now);
    if (left == null) return;
    final second = (left.inMilliseconds / 1000).ceil();
    if (second <= 3 && second >= 1 && second != _lastBeepSecond) {
      _lastBeepSecond = second;
      if (_hidden) return;
      final prefs = _prefs;
      if (prefs.sound) unawaited(widget.beeper.tick());
      if (prefs.vibration) unawaited(widget.beeper.buzzShort());
    }
  }

  void _act(void Function(DateTime now) action, {bool fromNotification = false}) {
    final now = _now;
    final before = _engine.stepIndex;
    action(now);
    if (_engine.stepIndex != before) _lastBeepSecond = null;
    _awaitTick(before);
    if (_engine.isFinished) {
      _finish(save: true, fromNotification: fromNotification);
      return;
    }
    _save();
    setState(() {});
  }

  Future<void> _finish({required bool save, bool fromNotification = false}) async {
    if (_closing) return;
    _closing = true;
    _timer?.cancel();
    // Ended by a timer while the phone slept: then, not now.
    final now = _engine.finishedAt ?? _now;
    if (_hidden) {
      final alerts = this.widget.alerts;
      // Ended by a timer, its own alert says so.
      unawaited(fromNotification ? alerts.showFinished(l) : alerts.cancelOngoing());
    }
    final state = AppScope.of(context);
    final navigator = Navigator.of(context);
    // Resumed from its notification, a workout can end under a question or
    // another screen: those go first, or they would be closed in its place.
    final route = ModalRoute.of(context);
    navigator.popUntil((r) => r == route || r.isFirst);
    await state.saveActiveWorkout(null);
    if (!save) {
      navigator.pop();
      return;
    }
    final log = _engine.finish(now, id: AppState.newId('session'));
    final earlier = _engine.earlier?.id;
    final records = state.newRecords(log, excluding: earlier);
    if (log.sets.isNotEmpty) await state.saveSession(log, replaces: earlier);
    if (!mounted) return;
    // Another round runs the routines once more (the warm-up that opens the
    // day stays out) and adds its sets to this workout.
    final done = [
      for (final r in _engine.routines)
        if (log.routineIds.contains(r.id)) r,
    ];
    final again = [
      for (final r in done)
        if (!(r.isWarmUp && r.prependToEveryWorkout)) r.copyWith(rounds: 1),
    ];
    final routines = again.isEmpty ? [for (final r in done) r.copyWith(rounds: 1)] : again;
    // The routine may have just taken the changes: the extra round follows it.
    Routine latest(Routine r) {
      final saved = state.routineById(r.id);
      return saved != null && listEquals(_ids(saved), _ids(r)) ? saved.copyWith(rounds: 1) : r;
    }

    final changed = _engine.changedSets;
    final swaps = _engine.swaps;
    final rounds = _engine.roundOffset + done.map((r) => r.rounds).reduce((a, b) => a > b ? a : b);
    final widget = this.widget;
    await navigator.pushReplacement(MaterialPageRoute<void>(
      builder: (context) => WorkoutSummaryScreen(
        log: log,
        records: records,
        units: widget.units,
        changes: log.sets.isEmpty ? const [] : routineChanges(changed, state.routines, swaps: swaps),
        onAnotherRound: log.sets.isEmpty
            ? null
            : () => Navigator.of(context).pushReplacement(playerRoute(
                  (_) => PlayerScreen(
                    routines: [for (final r in routines) latest(r)],
                    units: widget.units,
                    alerts: widget.alerts,
                    beeper: widget.beeper,
                    clock: widget.clock,
                    earlier: log,
                    earlierChanges: changed,
                    earlierSwaps: swaps,
                    roundOffset: rounds,
                  ),
                )),
      ),
    ));
  }

  static List<String> _ids(Routine r) => [for (final e in r.exercises) e.exerciseId];

  /// Stops the workout, or its lead-in, while a question is on screen.
  /// Returns what makes it go on, if it was going and no button of a
  /// notification has decided otherwise meanwhile.
  VoidCallback _hold() {
    if (_introRunning) {
      _intro.stop();
      return () => _intro.forward();
    }
    _endTurn();
    if (_engine.isPaused) return () {};
    _act(_engine.pause);
    final taps = _notificationTaps;
    return () {
      if (_engine.isPaused && taps == _notificationTaps) _act(_engine.resume);
    };
  }

  Future<void> _askStop() async {
    final resume = _hold();
    final now = _now;
    final done = countExercises(_engine.performedSets);
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: StillsetColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.endWorkoutTitle, style: StillsetFonts.heading(22)),
              const SizedBox(height: 6),
              Text(
                l.endWorkoutBody('$done', _engine.exerciseCount, Fmt.clock(_engine.activeTime(now))),
                style: TextStyle(color: StillsetColors.textSecondary),
              ),
              const SizedBox(height: 20),
              FilledButton(
                key: const Key('player.saveAndEnd'),
                onPressed: () => Navigator.pop(context, 'save'),
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                child: Text(l.saveAndEnd),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, 'continue'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                child: Text(l.continueWorkout),
              ),
              const SizedBox(height: 6),
              TextButton(
                key: const Key('player.discard'),
                onPressed: () => Navigator.pop(context, 'discard'),
                style: TextButton.styleFrom(foregroundColor: StillsetColors.danger),
                child: Text(l.discardSession),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case 'save':
        await _finish(save: true);
      case 'discard':
        await _finish(save: false);
      default:
        resume();
    }
  }

  /// The set to do, "Serie 2 di 4", with its side if it has one.
  String _setNow() {
    final step = _engine.step!;
    final e = _engine.currentExercise.exercise;
    final set = l.setOfLong(step.setIndex + 1, e.sets.length);
    return step.side == null ? set : '$set · ${l.sideShort(step.side!, e.limb)}';
  }

  /// What the set asks for, "10 ripetizioni · 50 kg", to read beside the
  /// drawing.
  String _goal() {
    final set = _engine.currentSet;
    final alternating = _engine.currentExercise.exercise.isAlternating && _engine.step?.side == null;
    return [
      if (set.reps case final reps?) alternating ? fmt.eachSide(reps) : l.repCount(reps) else Fmt.duration(set.duration!),
      ?fmt.load(set.weightKg, set.incline, widget.units),
    ].join(' · ');
  }

  Future<void> _openDetail() async {
    _endTurn();
    final wasPaused = _engine.isPaused;
    _act(_engine.pause);
    final session = _engine.currentExercise;
    final current = session.exercise;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ExerciseDetailScreen(
          exercise: current,
          catalogEntry: AppScope.of(context).exerciseById(current.exerciseId),
          header: '${_setNow()} · ${l.paused}'.toUpperCase(),
          goal: _goal(),
          original: session.isSwapped ? session.planned : null,
          onSwap: _engine.canSwap ? _swap : null,
          // The note is the routine's: not for an exercise of today only.
          onNote: session.isSwapped ? null : (note) {
            final index = session.number - 1;
            setState(() => _engine.setNote(session.routine.id, index, note));
            _save();
            unawaited(AppScope.of(context).saveNote(session.routine.id, index, current.exerciseId, note));
          },
        ),
      ),
    );
    if (!mounted) return;
    _endTickWait();
    if (!wasPaused) _act(_engine.resume);
  }

  /// Puts [other] in the place of the exercise on screen, only for today.
  void _swap(Exercise other) {
    final session = _engine.currentExercise;
    if (other.id == session.exercise.exerciseId) return;
    final planned = session.planned;
    final to = other.id == planned.exerciseId
        ? planned
        : planned.swappedFor(
            other,
            entry: AppScope.of(context).exerciseById(planned.exerciseId),
            languageCode: Localizations.localeOf(context).languageCode,
          );
    _act((now) => _engine.swapExercise(to, now));
  }

  /// The menu in the exercise's box. The workout stands still meanwhile, or
  /// the set could end and the choice go to the next exercise.
  Future<void> _openMenu() async {
    final resume = _hold();
    final session = _engine.currentExercise;
    final current = session.exercise;
    final original = session.isSwapped ? session.planned : null;
    final sets = current.sets.length;
    final action = await showExerciseMenu(
      context,
      name: _name(current),
      items: [
        if (_engine.canAddSet)
          ExerciseMenuItem(
            action: ExerciseAction.addSet,
            icon: Icons.add_rounded,
            title: l.addSet,
            detail: l.addSetDetail(sets, sets + 1),
          ),
        if (_engine.canChooseSide)
          ExerciseMenuItem(
            action: ExerciseAction.sides,
            icon: Icons.looks_one_outlined,
            title: _engine.onlySide == null ? l.oneSideToday : l.bothSidesToday,
            detail: l.onlyToday,
          ),
        if (_engine.canSwap)
          ExerciseMenuItem(
            action: ExerciseAction.swap,
            icon: Icons.swap_horiz_rounded,
            title: l.swapExercise,
            detail: original == null ? l.onlyToday : l.onlyTodayInsteadOf(_name(original)),
          ),
        if (_engine.canSkipWarmUp)
          ExerciseMenuItem(
            action: ExerciseAction.skipWarmUp,
            icon: Icons.skip_next_rounded,
            title: l.skipWarmUp,
            detail: l.nextUp(_engine.routinesLeft.map((r) => r.name).join(' + ')),
          ),
      ],
    );
    if (!mounted) return;
    switch (action) {
      case ExerciseAction.addSet:
        _act((_) => _engine.addSet());
      case ExerciseAction.sides:
        if (_engine.onlySide != null) {
          _act((now) => _engine.chooseSides(SideChoice.both, now));
        } else {
          final side = await showSideChoice(
            context,
            title: l.oneSideToday,
            hint: l.onlyToday,
            limb: current.limb,
            whole: true,
            first: _engine.startSideOf(_engine.step!.exerciseIndex)!,
          );
          if (!mounted) return;
          if (side != null) {
            _act((now) => _engine.chooseSides(side == BodySide.left ? SideChoice.left : SideChoice.right, now));
          }
        }
      case ExerciseAction.swap:
        final other = await showAlternatives(context, exercise: current, original: original);
        if (!mounted) return;
        if (other != null) _swap(other);
      case ExerciseAction.skipWarmUp:
        _act(_engine.skipRoutine);
      case null:
        break;
    }
    resume();
  }

  /// The average MET of the session's exercises; it does not change while
  /// the session runs.
  late final double _met = Calories.sessionMet([
    for (final se in _engine.exercises) AppScope.of(context).exerciseById(se.exercise.exerciseId),
  ]);

  /// What the person burns at rest, from the profile; null until there is a
  /// weight, which can be added from here.
  late double? _restingPerHour = Calories.restingPerHour(AppScope.of(context).profile, DateTime.now());

  /// Estimated calories so far, from the active time and the profile; null
  /// without a weight.
  int? _kcal(DateTime now) => switch (_restingPerHour) {
        null => null,
        final resting =>
          Calories.estimate(active: _engine.activeTime(now), restingPerHour: resting, met: _met).round(),
      };

  /// Opens or closes the side panel with the calories, for the next workouts
  /// too.
  void _showCalories(bool show) =>
      unawaited(AppScope.of(context).saveWorkoutPrefs(_prefs.copyWith(showCalories: show)));

  /// In place of the calories when the weight is unknown.
  Future<void> _askWeight() async {
    final state = AppScope.of(context);
    final resume = _hold();
    final add = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.caloriesEstimated),
        content: Text(l.addWeightHint),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.notNow)),
          FilledButton(
            key: const Key('player.addWeight'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.addWeight),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (add != true) return resume();
    final edited = await EditProfileScreen.open(
      context,
      state.profile ?? Profile(units: widget.units),
      startAtWeight: true,
    );
    if (edited != null) await state.saveProfile(edited);
    if (!mounted) return;
    setState(() => _restingPerHour = Calories.restingPerHour(state.profile, DateTime.now()));
    if (_restingPerHour != null) _showCalories(true);
    resume();
  }

  String _name(RoutineExercise e) => context.exerciseName(e.exerciseId, e.name);

  String _exerciseCounter() {
    final se = _engine.exercises[_engine.step?.exerciseIndex ?? 0];
    return l.exerciseOf(se.number, se.count);
  }

  /// Remaining time rounded up, so a 45 s set starts at 0:45.
  static String _countdown(Duration d) {
    final s = (d.inMilliseconds / 1000).ceil();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  /// How far the phone's text size enlarges the workout. The page doesn't
  /// scroll, so larger text around the ring would only make smaller the
  /// number inside it, the one to read from afar.
  static const _maxTextScale = 1.2;

  @override
  Widget build(BuildContext context) =>
      MediaQuery.withClampedTextScaling(maxScaleFactor: _maxTextScale, child: Builder(builder: _page));

  Widget _page(BuildContext context) {
    final step = _engine.step;
    if (step == null) return const Scaffold();
    final now = _now;
    final intro = _introRunning;
    // During the lead-in, or under the finger that turns the ring, the
    // workout waits, but it is not "paused".
    // At the end of the warm-up it waits anyway.
    final paused = _engine.isPaused && !intro && !_turning && !_engine.isWarmUpDone;
    final k = step.exerciseIndex;
    final se = _engine.exercises[k];
    final e = se.exercise;
    final isRepWork = step.kind == StepKind.work && !step.isTimed;

    if (_minimized && _engine.isWarmUpDone) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _expand();
        },
        child: _MiniBar(
          state: _MiniState.warmUpDone,
          label: l.warmUpDoneTitle,
          title: l.nextUp(_engine.routinesLeft.map((r) => r.name).join(' + ')),
          detail: _routinesInfo(_engine.routinesLeft),
          value: '',
          progress: 1,
          onOpen: _expand,
          onStop: _askStop,
          onAction: _startAfterWarmUp,
        ),
      );
    }

    if (_minimized) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _expand();
        },
        child: _MiniBar(
          state: switch (step.kind) {
            _ when paused => _MiniState.paused,
            StepKind.restSet || StepKind.restExercise => _MiniState.rest,
            StepKind.ready => _MiniState.ready,
            _ when isRepWork => _MiniState.reps,
            _ => _MiniState.work,
          },
          label: paused
              ? l.paused
              : switch (step.kind) {
                  StepKind.ready => step.isSideChange ? l.nowSide(step.side!) : l.ready,
                  StepKind.work => step.isTimed ? l.work : l.reps,
                  _ => l.rest,
                },
          title: step.kind == StepKind.work || step.kind == StepKind.ready ? _name(e) : l.nextUp(_name(e)),
          detail: step.kind == StepKind.restExercise
              ? _exerciseCounter()
              // The side matters more than the place in the routine.
              : step.side != null
              ? '${l.setOfLong(step.setIndex + 1, e.sets.length)} · ${l.sideName(step.side!, e.limb)}'
              : '${_exerciseCounter()} · ${Fmt.of(context).midSentence(l.setOfLong(step.setIndex + 1, e.sets.length))}',
          value: isRepWork
              ? '${_engine.currentSet.reps}'
              : _countdown(_engine.remaining(now) ?? Duration.zero),
          progress: _engine.exerciseProgress(now)[k],
          onOpen: _expand,
          onStop: _askStop,
          onAction: () => switch (step.kind) {
            _ when paused || isRepWork => _onMain(paused, isRepWork),
            StepKind.restSet || StepKind.restExercise => _act(_engine.next),
            _ => _act(_engine.pause),
          },
        ),
      );
    }

    // The lead-in: everything but the ring comes in after the ring fills.
    final t = intro ? _intro.value : 1.0;
    final shown = intro
        ? Curves.easeInOut.transform(((t - _introFilled) / (_introShown - _introFilled)).clamp(0.0, 1.0))
        : 1.0;
    Widget fade(Widget child) => intro ? Opacity(opacity: shown, child: child) : child;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_locked && !_filling) _askStop();
      },
      child: Scaffold(
        body: Stack(children: [
          if (!_engine.isWarmUpDone) Positioned.fill(child: fade(_light(step, now, paused))),
          SafeArea(
          child: IgnorePointer(
            ignoring: intro || _filling,
            child: Stack(
            children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                fade(_topBar(now, locked: false)),
                const SizedBox(height: 8),
                fade(ExerciseBars(progress: _engine.routineProgress(now))),
                if (_engine.isWarmUpDone) ...[
                  Expanded(
                    child: _WarmUpDone(
                      name: _engine.routinesLeft.map((r) => r.name).join(' + '),
                      info: _routinesInfo(_engine.routinesLeft),
                    ),
                  ),
                  _WarmUpDoneButtons(onStart: _startAfterWarmUp, onEnd: () => _finish(save: true)),
                ] else ...[
                // Together with the bar and the line of the exercises, always
                // as high: the ring never moves.
                SizedBox(
                  height: PlayerScreen._headHeight * MediaQuery.textScalerOf(context).scale(10) / 10,
                  child: fade(Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 9),
                      _CounterRow(engine: _engine, step: step),
                      const SizedBox(height: 10),
                      Expanded(child: _card(step, e)),
                    ],
                  )),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) => Column(
                      children: [
                        SizedBox.square(
                          dimension: math.max(0, math.min(300, math.min(box.maxWidth, box.maxHeight - _loadHeight - 46))),
                          // The side panel follows the ring's centre.
                          child: CompositedTransformTarget(
                            link: _ringSide,
                            child: intro ? _introRing(t, fade(_ring(step, now, paused, e))) : _ring(step, now, paused, e),
                          ),
                        ),
                        // Always the same height, so the ring is as large in
                        // every step.
                        fade(SizedBox(
                          height: _loadHeight,
                          child: Center(
                            // Large text shrinks to fit.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: step.kind == StepKind.work ? _loadControl(step) : null,
                            ),
                          ),
                        )),
                        // Until a first workout is saved, a set with reps says what to do:
                        // the time doesn't start, the person sets the pace.
                        fade(isRepWork && !paused && widget.earlier == null && AppScope.of(context).sessions.isEmpty
                            ? _HintRow(l.firstRepSet(_engine.currentSet.reps!), guide: true)
                            : _HintRow(_hint(step, paused))),
                      ],
                    ),
                  ),
                ),
                fade(_Controls(
                  paused: paused,
                  repWork: isRepWork,
                  doneShown: _tickShown,
                  onPrevious: () => _move(_engine.previous),
                  onNext: () => _move(_engine.next),
                  onNextHeld: _engine.canSkipRoutine ? _askSkipRoutine : null,
                  onMain: () => _onMain(paused, isRepWork),
                )),
                ],
              ],
            ),
          ),
              // Out here, not beside the ring: a tap must reach it at the
              // screen's edge, past the page margin.
              if (!_engine.isWarmUpDone)
              Positioned(
                left: 0,
                top: 0,
                child: CompositedTransformFollower(
                  link: _ringSide,
                  showWhenUnlinked: false,
                  targetAnchor: Alignment.center,
                  followerAnchor: Alignment.centerRight,
                  // From the ring's centre (the middle of the screen) to the
                  // right edge.
                  offset: Offset(MediaQuery.sizeOf(context).width / 2 - MediaQuery.paddingOf(context).left, 0),
                  child: fade(_StatsPanel(
                    open: _prefs.showCalories,
                    kcal: _kcal(now),
                    onToggle: () => _restingPerHour == null ? _askWeight() : _showCalories(!_prefs.showCalories),
                  )),
                ),
              ),
              if (_locked) ..._lockOverlay(now, isRepWork, paused),
            ],
          ),
          ),
        ),
        ]),
      ),
    );
  }

  /// "5 esercizi · circa 40 min" for the routines still to do.
  String _routinesInfo(List<Routine> routines) {
    final exercises = routines.fold<int>(0, (n, r) => n + r.exercises.length);
    final duration = routines.fold<Duration>(Duration.zero, (d, r) => d + r.estimatedDuration(_engine.sidePrefs));
    return '${fmt.exercises(exercises)} · ${fmt.minutes(duration)}';
  }

  /// The lead-in's ring, over the workout's own: blue, it fills, stays while
  /// the workout fades in, then empties onto the first set.
  Widget _introRing(double t, Widget ring) {
    final double blue;
    if (t <= _introFilled) {
      blue = Curves.easeInOut.transform(t / _introFilled);
    } else if (t <= _introShown) {
      blue = 1;
    } else {
      blue = 1 - Curves.easeInOut.transform((t - _introShown) / (1 - _introShown));
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        // The empty ring is there from the start; what it holds fades in.
        Positioned.fill(child: ProgressRing(progress: 0, colors: RingColors.rest, child: SizedBox.shrink())),
        ring,
        Positioned.fill(
          child: ProgressRing(
            key: const Key('player.intro'),
            progress: blue,
            colors: RingColors.rest,
            bare: true,
            child: const SizedBox.shrink(),
          ),
        ),
      ],
    );
  }

  /// What the light at the bottom shows: the set or the rest under way.
  Widget _light(WorkoutStep step, DateTime now, bool paused) {
    final left = _engine.remaining(now);
    if (step.kind == StepKind.work) {
      final progress = left == null ? _filled.transform(_fill.value) : 1 - left.inMilliseconds / _engine.stepLength()!.inMilliseconds;
      return WorkoutLight(progress: progress, rest: paused ? 1 : 0);
    }
    // In its last four seconds the rest gives way to the work.
    final length = _engine.stepLength()!.inMilliseconds;
    final leaving = left!.inMilliseconds / math.min(4000, length * .4);
    return WorkoutLight(progress: 1 - left.inMilliseconds / length, rest: paused ? 1 : leaving);
  }

  /// The exercise under way, or in a rest the one that comes next.
  Widget _card(WorkoutStep step, RoutineExercise e) {
    final session = _engine.currentExercise;
    final entry = AppScope.of(context).exerciseById(e.exerciseId);
    final muscle = entry?.primaryMuscles.firstOrNull;
    // The person's own words come before the record and the muscle.
    final note = session.isSwapped ? l.onlyTodayInsteadOf(_name(session.planned)) : e.note;
    return _ExerciseCard(
      exercise: e,
      catalogEntry: entry,
      side: step.side,
      title: step.isRest ? l.nextUp(_name(e)) : _name(e),
      subtitle: step.isRest && step.side != null
          ? '${l.setOfLong(step.setIndex + 1, e.sets.length)} · ${l.sideName(step.side!, e.limb)}'
          : _lastTime(e) ?? fmt.sets(e, widget.units),
      detail: note ?? [?_record(e), if (muscle != null) fmt.muscle(muscle)].join(' · '),
      // A rest runs on: nothing to open, nothing to choose.
      onTap: step.isRest ? null : _openDetail,
      onMenu: step.isRest ? null : _openMenu,
    );
  }

  /// "Ultima volta: 4 × 10 a 17,5 kg" from the most recent workout.
  String? _lastTime(RoutineExercise e) {
    final last = AppScope.of(context).lastPerformance(e.exerciseId);
    if (last == null) return null;
    final count = wholeSets(last).length;
    final first = last.first;
    final amount = first.reps != null ? '${first.reps}' : Fmt.duration(first.duration ?? Duration.zero);
    final load = fmt.load(first.weightKg, first.incline, widget.units);
    return load == null ? l.lastTime('$count', amount) : l.lastTimeWeight('$count', amount, load);
  }

  /// "Record: 25 kg × 8" from every workout so far.
  String? _record(RoutineExercise e) {
    final best = AppScope.of(context).personalBest(e.exerciseId);
    if (best == null) return null;
    final String value;
    if (best.duration != null) {
      value = Fmt.duration(best.duration!);
    } else if (best.weightKg != null) {
      value = '${fmt.weight(best.weightKg!, widget.units)} × ${best.reps ?? 0}';
    } else {
      value = '${best.reps ?? 0}';
    }
    return l.personalBest(value);
  }

  Widget _ring(WorkoutStep step, DateTime now, bool paused, RoutineExercise e) {
    final colors = paused
        ? RingColors.rest
        : step.kind == StepKind.work
        ? RingColors.work
        : RingColors.rest;
    final label = paused
        ? l.paused.toUpperCase()
        : switch (step.kind) {
            StepKind.ready when step.isSideChange => l.nowSide(step.side!).toUpperCase(),
            StepKind.ready => l.ready.toUpperCase(),
            StepKind.work when step.side != null => l.sideName(step.side!, e.limb).toUpperCase(),
            StepKind.work => l.verb(RingVerb.of(AppScope.of(context).catalog.byId(e.exerciseId))).toUpperCase(),
            _ => l.rest.toUpperCase(),
          };
    // What to do, or which side the set is on, is read from afar.
    final large = !paused && (step.kind == StepKind.work || step.isSideChange);
    final labelStyle = large
        ? StillsetFonts.label(color: step.kind == StepKind.work ? StillsetColors.work : StillsetColors.rest)
            .copyWith(fontSize: 17)
        : StillsetFonts.label(color: StillsetColors.rest);
    // No wider than the number and its − and +: a long name in some language
    // gets smaller by itself, not the number with it.
    final labelText = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: step.isTimed ? 165 : 190),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(label, key: const Key('player.ringLabel'), maxLines: 1, style: labelStyle),
      ),
    );

    if (step.kind == StepKind.work && !step.isTimed) {
      final reps = _engine.currentSet.reps!;
      return ProgressRing(
        // Empty until "Fatto", like a timed set that has just started: the
        // sets done are in the bars and the counter above.
        progress: _filled.transform(_fill.value),
        colors: colors,
      // Blue is also the rest's colour: the breathing halo tells a pause.
      paused: paused,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            labelText,
            FittedBox(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  StepButton(
                    size: 44,
                    icon: Icons.remove_rounded,
                    tooltip: l.fewerReps,
                    onStep: () => _act((_) => _engine.changeReps(-1)),
                    onHeld: (large) => setState(() => _engine.setReps(Fmt.nextReps(_engine.currentSet.reps!, -1, large: large))),
                    onHoldEnd: _saveHeld,
                  ),
                  // Three digits shrink to stay on one line; the box keeps its
                  // size, so − and + never move.
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _typeReps,
                    child: Container(
                      width: 110,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      height: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: _maxTextScale).scale(72) * 1.1,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$reps',
                          key: const Key('player.reps'),
                          maxLines: 1,
                          style: StillsetFonts.heading(72, weight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ),
                  StepButton(
                    size: 44,
                    icon: Icons.add_rounded,
                    tooltip: l.moreReps,
                    onStep: () => _act((_) => _engine.changeReps(1)),
                    onHeld: (large) => setState(() => _engine.setReps(Fmt.nextReps(_engine.currentSet.reps!, 1, large: large))),
                    onHoldEnd: _saveHeld,
                  ),
                ],
              ),
            ),
            Text(
              e.isAlternating && step.side == null
                  ? fmt.eachSide(reps)
                  : l.target('${_engine.targetOf(step.exerciseIndex, step.setIndex).reps}'),
              style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
            ),
          ],
        ),
      );
    }

    final length = _engine.stepLength()!;
    final left = _engine.remaining(now)!;
    final progress = 1 - left.inMilliseconds / length.inMilliseconds;
    final big = step.kind == StepKind.ready ? '${(left.inMilliseconds / 1000).ceil()}' : _countdown(left);
    Widget inside(Duration? change) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            labelText,
            // In a small ring the round top leaves no room beside the name: a
            // wider content gets a little smaller as a whole.
            SizedBox(width: step.side != null && large ? 190 : null, height: 2),
            FittedBox(
              child: Text(
                big,
                key: const Key('player.time'),
                style: StillsetFonts.heading(72, weight: FontWeight.w600),
              ),
            ),
            if (step.kind != StepKind.ready)
              SizedBox(
                height: MediaQuery.textScalerOf(context).scale(26),
                child: Center(
                  child: change == null
                      ? Text(l.ofTime(_countdown(length)), style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary))
                      : Text(
                          '${change.isNegative ? '−' : '+'}${change.abs().inSeconds < 60 ? '${change.abs().inSeconds} s' : _countdown(change.abs())}',
                          key: const Key('player.turned'),
                          style: StillsetFonts.heading(20, color: colors[1]),
                        ),
                ),
              ),
          ],
        );
    // The countdown to the first set is too short to be worth changing.
    if (step.kind == StepKind.ready) {
      return ProgressRing(progress: progress, colors: colors, paused: paused, child: inside(null));
    }
    return TurnRing(
      key: ValueKey(_engine.stepIndex),
      progress: progress,
      colors: colors,
      paused: paused,
      left: left,
      onHold: _startTurn,
      onLeft: _turnTo,
      onRelease: _endTurn,
      label: '$label, ${l.timeLeft}',
      format: _countdown,
      builder: (_, change) => inside(change),
    );
  }

  /// The room under the ring for [_loadControl].
  static const _loadHeight = 88.0;

  /// Written to the phone once the finger is up, not at every step.
  void _saveHeld() => _act((_) {});

  Future<void> _typeReps() async {
    final at = _engine.stepIndex;
    final typed = await typeNumber(context, label: l.reps, text: '${_engine.currentSet.reps}');
    // The workout may have gone on, from the notification for example.
    if (typed == null || !mounted || _engine.stepIndex != at) return;
    _act((_) => _engine.setReps(typed.round()));
  }

  /// A treadmill has its incline in the place of the weight.
  bool get _hasIncline =>
      AppScope.of(context).exerciseById(_engine.currentExercise.exercise.exerciseId)?.hasIncline ?? false;

  void _setLoad(double? value) =>
      _act((_) => _hasIncline ? _engine.setIncline(value) : _engine.setWeight(value));

  Future<void> _typeLoad() async {
    final at = _engine.stepIndex;
    final incline = _hasIncline;
    final now = incline ? _engine.currentSet.incline : _engine.currentSet.weightKg;
    final typed = await typeNumber(
      context,
      label: incline ? l.incline : l.weight,
      text: now == null ? '' : fmt.number(incline ? now : Fmt.weightValue(now, widget.units)),
      unit: incline ? '%' : Fmt.weightUnit(widget.units),
      decimal: true,
    );
    if (typed == null || !mounted || _engine.stepIndex != at) return;
    _setLoad(incline ? Fmt.typedIncline(typed) : Fmt.typedWeight(typed, widget.units));
  }

  /// The weight or incline on the way while − or + is held down, and the step
  /// it is for. The engine gets only the last one: it changes the next equal
  /// sets too, and going through the value of a different set would take it
  /// along.
  ({int step, double? value})? _heldLoad;

  /// Under the ring: the weight or, on a treadmill, the incline. Always there
  /// in a set with reps.
  Widget? _loadControl(WorkoutStep step) {
    final incline = _hasIncline;
    final held = _heldLoad?.step == _engine.stepIndex ? _heldLoad : null;
    final now = held != null
        ? held.value
        : incline
        ? _engine.currentSet.incline
        : _engine.currentSet.weightKg;
    if (step.isTimed && held == null && now == null) return null;
    double? next(int direction, {bool large = false}) => incline
        ? Fmt.nextIncline(now, direction, large: large)
        : Fmt.nextWeight(now, direction, widget.units, large: large);
    StepButton button(IconData icon, String tooltip, int direction) => StepButton(
      size: 44,
      icon: icon,
      tooltip: tooltip,
      onStep: direction < 0 && now == null ? null : () => _setLoad(next(direction)),
      onHeld: (large) =>
          setState(() => _heldLoad = (step: _engine.stepIndex, value: next(direction, large: large))),
      onHoldEnd: () {
        final last = _heldLoad;
        _heldLoad = null;
        if (last != null && last.step == _engine.stepIndex) _setLoad(last.value);
      },
    );

    return _Pill(
      label: incline ? l.incline : l.weight,
      valueKey: Key(incline ? 'player.incline' : 'player.weight'),
      minus: button(Icons.remove_rounded, incline ? l.lessIncline : l.lessWeight, -1),
      plus: button(Icons.add_rounded, incline ? l.moreIncline : l.moreWeight, 1),
      onType: _typeLoad,
      value: switch (now) {
        null => '—',
        final v when incline => fmt.incline(v),
        final v => fmt.number(Fmt.weightValue(v, widget.units)),
      },
      unit: incline || now == null ? null : Fmt.weightUnit(widget.units),
    );
  }

  String _hint(WorkoutStep step, bool paused) {
    if (paused) return l.tapToResume;
    final i = _engine.stepIndex;
    final next = i + 1 < _engine.steps.length ? _engine.steps[i + 1] : null;
    switch (step.kind) {
      case StepKind.ready:
        return l.startsByItself;
      case StepKind.restSet:
      case StepKind.restExercise:
        return l.notifyWhenRestEnds;
      case StepKind.warmUpDone:
        return '';
      case StepKind.work:
        if (next == null) return l.lastSet;
        if (next.kind == StepKind.warmUpDone) return l.lastWarmUpSet;
        String auto(String text) => step.isTimed ? l.automatically(text) : text;
        final exercise = _engine.exercises[step.exerciseIndex].exercise;
        if (next.part > step.part) {
          return auto(l.thenSide(fmt.midSentence(l.sideName(next.side!, exercise.limb))));
        }
        if (exercise.isAlternating && step.side == null) {
          return l.startFrom(_engine.startSideOf(step.exerciseIndex)!);
        }
        final after = _name(_engine.exercises[next.exerciseIndex].exercise);
        // In a superset the next set is another exercise's, with no rest.
        if (next.kind == StepKind.work && next.exerciseIndex != step.exerciseIndex) {
          return auto(l.thenNoRest(after));
        }
        final w = _engine.steps.skip(i + 1).firstWhere((s) => s.kind == StepKind.work, orElse: () => next);
        if (w.exerciseIndex == step.exerciseIndex) return auto(l.thenSet(w.setIndex + 1));
        return auto(l.thenExercise(_name(_engine.exercises[w.exerciseIndex].exercise)));
    }
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.clock,
    required this.title,
    required this.onStop,
    required this.locked,
    required this.onLock,
    required this.onUnlock,
    this.onMinimize,
  });

  final String clock;
  final String title;
  final VoidCallback onStop;
  final bool locked;
  final VoidCallback onLock;
  final VoidCallback onUnlock;

  /// Shrinks the workout to a bar above the tabs.
  final VoidCallback? onMinimize;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SizedBox(
      height: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!locked)
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                key: const Key('player.minimize'),
                tooltip: l.minimizeWorkout,
                onPressed: onMinimize,
                style: IconButton.styleFrom(
                  backgroundColor: StillsetColors.surface,
                  side: BorderSide(color: StillsetColors.border),
                  fixedSize: const Size(44, 44),
                ),
                icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 24),
              ),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!locked) ...[
                  IconButton(
                    key: const Key('player.stop'),
                    tooltip: l.endSession,
                    onPressed: onStop,
                    style: IconButton.styleFrom(
                      backgroundColor: StillsetColors.surface,
                      side: BorderSide(color: StillsetColors.border),
                      fixedSize: const Size(44, 44),
                    ),
                    icon: const Icon(Icons.stop_rounded, size: 20),
                  ),
                  const SizedBox(width: 8),
                ],
                IconButton(
                  key: const Key('player.lock'),
                  tooltip: l.lockScreen,
                  onPressed: locked ? null : onLock,
                  style: IconButton.styleFrom(
                    backgroundColor: StillsetColors.surface,
                    disabledBackgroundColor: StillsetColors.surface,
                    side: BorderSide(color: StillsetColors.border),
                    fixedSize: const Size(44, 44),
                  ),
                  icon: Icon(
                    locked ? Icons.lock_rounded : Icons.lock_open_rounded,
                    size: 19,
                    color: locked ? StillsetColors.work : StillsetColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (!locked)
            Positioned(
              left: 56,
              right: 104,
              top: 0,
              bottom: 0,
              child: LayoutBuilder(
                builder: (context, box) => FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(clock, style: StillsetFonts.heading(17)),
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: StillsetColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          if (locked)
            Padding(
              padding: const EdgeInsets.only(right: 60),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _UnlockPill(onUnlock: onUnlock),
              ),
            ),
        ],
      ),
    );
  }
}

/// "Tieni premuto per sbloccare": holding it for a moment unlocks the
/// screen, so a pocket or a sleeve can't.
class _UnlockPill extends StatefulWidget {
  const _UnlockPill({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  State<_UnlockPill> createState() => _UnlockPillState();
}

class _UnlockPillState extends State<_UnlockPill> with SingleTickerProviderStateMixin {
  late final AnimationController _hold = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onUnlock();
    });

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return GestureDetector(
      key: const Key('player.unlock'),
      onTapDown: (_) => _hold.forward(),
      onTapUp: (_) => _hold.reverse(),
      onTapCancel: () => _hold.reverse(),
      child: Container(
        height: 44,
        padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
        decoration: BoxDecoration(
          color: StillsetColors.surfaceRaised,
          border: Border.all(color: StillsetColors.border),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 32,
              height: 32,
              child: AnimatedBuilder(
                animation: _hold,
                builder: (context, _) => CircularProgressIndicator(
                  value: _hold.value,
                  strokeWidth: 3,
                  color: StillsetColors.work,
                  backgroundColor: StillsetColors.border,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                l.holdToUnlock,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({required this.engine, required this.step});

  final WorkoutEngine engine;
  final WorkoutStep step;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final se = engine.exercises[step.exerciseIndex];
    final n = se.count;
    final e = se.exercise;
    final superset = se.inSuperset && step.kind != StepKind.restExercise;
    final left = switch (step.kind) {
      StepKind.restExercise => l.rest,
      _ when superset => l.supersetOf(step.exerciseIndex - se.groupStart + 1, se.groupEnd - se.groupStart + 1),
      _ => l.exerciseOf(se.number, n),
    }.toUpperCase();
    var right = step.kind == StepKind.restExercise ? l.nextOf(se.number, n) : l.setOf(step.setIndex + 1, e.sets.length);
    if (step.kind != StepKind.restExercise && step.setIndex < e.sets.length) {
      final type = switch (e.sets[step.setIndex].type) {
        SetType.normal => null,
        SetType.warmUp => l.setTypeWarmUp,
        SetType.failure => l.setTypeFailure,
        SetType.drop => l.setTypeDrop,
      };
      if (type != null) right = '$type · $right';
    }
    if (engine.hasRounds(step.exerciseIndex)) {
      final (round, rounds) = engine.roundOf(step.exerciseIndex);
      right = '${rounds == null ? l.roundN(round) : l.roundOf(round, rounds)} · $right';
    }
    right = right.toUpperCase();
    return Row(
      children: [
        Expanded(
          child: Text(
            left,
            overflow: TextOverflow.ellipsis,
            style: superset ? StillsetFonts.label().copyWith(color: StillsetColors.work) : StillsetFonts.label(),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(right, textAlign: TextAlign.end, overflow: TextOverflow.ellipsis, style: StillsetFonts.label()),
        ),
      ],
    );
  }
}

/// The exercise: its drawing, its name and what is good to know now.
class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.catalogEntry,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.onMenu,
    required this.detail,
    this.side,
  });

  final RoutineExercise exercise;
  final Exercise? catalogEntry;
  final String title;
  final String subtitle;
  final String detail;

  /// The side at work, for a drawing that shows it.
  final BodySide? side;
  final VoidCallback? onTap;

  /// Opens what can be done to the exercise, such as one more set.
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final small = TextStyle(fontSize: 13, height: 1.35, color: StillsetColors.textSecondary);
    return Material(
      color: StillsetColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: StillsetColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('player.detail'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  decoration: BoxDecoration(color: StillsetColors.surfaceRaised, borderRadius: BorderRadius.circular(12)),
                  clipBehavior: Clip.antiAlias,
                  child: ExercisePhoto(
                    exercise: catalogEntry,
                    placeholder: ExerciseDrawing(
                      exerciseId: exercise.exerciseId,
                      side: side,
                      tempo: ExerciseTempo.of(catalogEntry),
                      sex: AppScope.maybeOf(context)?.profile?.drawings,
                      placeholder: ExercisePlaceholder(exercise: catalogEntry),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: SizedBox(
                      width: box.maxWidth,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _Title(title),
                          const SizedBox(height: 3),
                          // Whole, a little smaller if it must: the weight is at its end.
                          FittedBox(fit: BoxFit.scaleDown, child: Text(subtitle, maxLines: 1, style: small)),
                          Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: small),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (onMenu != null)
                IconButton(
                  key: const Key('player.menu'),
                  tooltip: l.exerciseMenu,
                  onPressed: onMenu,
                  style: IconButton.styleFrom(foregroundColor: StillsetColors.textPrimary, fixedSize: const Size(40, 48), padding: EdgeInsets.zero),
                  icon: const Icon(Icons.more_vert_rounded, size: 22),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The exercise's name, on one line or two: a long one gets smaller, down to
/// [_minSize].
class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  static const _maxSize = 23.0;
  static const _minSize = 16.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final scaler = MediaQuery.textScalerOf(context);
          var size = _maxSize;
          // One line if a slightly smaller name fits in it, else two.
          while (size > 18 && !_fits(size, 1, box.maxWidth, scaler)) {
            size -= 1;
          }
          final lines = _fits(size, 1, box.maxWidth, scaler) ? 1 : 2;
          while (size > _minSize && !_fits(size, lines, box.maxWidth, scaler)) {
            size -= 1;
          }
          return Text(
            text,
            key: const Key('player.title'),
            maxLines: lines,
            overflow: TextOverflow.ellipsis,
            style: StillsetFonts.heading(size),
          );
        },
      );

  bool _fits(double size, int lines, double width, TextScaler scaler) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: StillsetFonts.heading(size)),
      maxLines: lines,
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(maxWidth: width);
    final fits = !painter.didExceedMaxLines;
    painter.dispose();
    return fits;
  }
}

/// A rounded box with − and + around a value, under the ring.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.minus,
    required this.plus,
    required this.value,
    required this.label,
    required this.onType,
    this.unit,
    this.valueKey,
  });

  final Widget minus;
  final Widget plus;
  final String value;
  final String? unit;
  final String label;
  final VoidCallback onType;

  final Key? valueKey;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SectionLabel(label),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: StillsetColors.surface,
              border: Border.all(color: StillsetColors.border),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                minus,
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onType,
                  child: SizedBox(
                    width: 110,
                    height: 44,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text.rich(
                        ValueUnit.span(value, unit),
                        style: StillsetFonts.heading(26),
                        key: valueKey,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                plus,
              ],
            ),
          ),
        ],
      );
}

/// What comes next. Always the same height, also on two lines, so nothing
/// moves from one set to the other.
class _HintRow extends StatelessWidget {
  const _HintRow(this.text, {this.guide = false});

  final String text;

  /// Something to do, not only to know: brighter and larger.
  final bool guide;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 46,
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: guide ? 15 : 13,
              color: guide ? StillsetColors.textPrimary : StillsetColors.textTertiary,
            ),
          ),
        ),
      );
}

/// Previous, the main button (pause / resume / "Fatto") and next. The main
/// button never moves.
/// The end of the warm-up: what was done, and the workout that comes next.
class _WarmUpDone extends StatelessWidget {
  const _WarmUpDone({required this.name, required this.info});

  final String name;
  final String info;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Center(
      child: SingleChildScrollView(
        key: const Key('player.warmUpDone'),
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            SizedBox.square(
              dimension: 132,
              child: ProgressRing(
                progress: 1,
                colors: RingColors.work,
                child: Icon(Icons.check_rounded, size: 52, color: StillsetColors.work),
              ),
            ),
            const SizedBox(height: 28),
            WholeWords(l.warmUpDoneTitle, textAlign: TextAlign.center, style: StillsetFonts.heading(30)),
            const SizedBox(height: 8),
            Text(
              l.warmUpDoneQuestion,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: StillsetColors.textSecondary),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: SurfaceCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: StillsetFonts.heading(22)),
                    const SizedBox(height: 4),
                    Text(info, style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WarmUpDoneButtons extends StatelessWidget {
  const _WarmUpDoneButtons({required this.onStart, this.onEnd});

  final VoidCallback onStart;

  /// Saves the warm-up alone. Null on the locked screen, which has only the
  /// main button, in the same place.
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GradientButton(key: const Key('player.startWorkout'), label: l.startWorkout, onPressed: onStart),
        const SizedBox(height: 8),
        SizedBox(
          height: 48,
          child: onEnd == null
              ? null
              : TextButton(
                  key: const Key('player.endAfterWarmUp'),
                  onPressed: onEnd,
                  style: TextButton.styleFrom(foregroundColor: StillsetColors.textSecondary),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(l.endAfterWarmUp)),
                ),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.paused,
    required this.repWork,
    required this.doneShown,
    required this.onPrevious,
    required this.onNext,
    required this.onMain,
    this.onNextHeld,
    this.mainOnly = false,
  });

  /// Only the main button, for the locked screen.
  final bool mainOnly;
  final bool paused;
  final bool repWork;

  /// How visible the tick is: it comes later than the other buttons.
  final Animation<double> doneShown;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  /// Holding "next" for a second; null when there is no routine to go to.
  final VoidCallback? onNextHeld;
  final VoidCallback onMain;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final side = IconButton.styleFrom(
      backgroundColor: StillsetColors.surface,
      side: BorderSide(color: StillsetColors.border),
      fixedSize: const Size(56, 56),
    );
    final Widget main;
    if (repWork && !paused) {
      // Like "Inizia": the workout waits for this tap.
      main = AnimatedBuilder(
        animation: doneShown,
        // Not there at all while it waits, for touches and screen readers too.
        builder: (_, child) => doneShown.value == 0
            ? const SizedBox.shrink()
            : IgnorePointer(ignoring: doneShown.value < 1, child: Opacity(opacity: doneShown.value, child: child)),
        child: IconButton(
          key: const Key('player.done'),
          tooltip: l.done,
          onPressed: onMain,
          style: IconButton.styleFrom(
            foregroundColor: StillsetColors.background,
            fixedSize: const Size(84, 84),
          ).copyWith(backgroundBuilder: fullButton),
          icon: const Icon(Icons.check_rounded, size: 40),
        ),
      );
    } else {
      main = IconButton(
        key: const Key('player.main'),
        tooltip: paused ? l.resume : l.pause,
        onPressed: onMain,
        style: IconButton.styleFrom(
          backgroundColor: paused ? StillsetColors.rest : StillsetColors.textPrimary,
          foregroundColor: StillsetColors.background,
          fixedSize: const Size(84, 84),
        ),
        icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded, size: 36),
      );
    }
    return SizedBox(
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (!mainOnly)
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              key: const Key('player.previous'),
              tooltip: l.back,
              onPressed: onPrevious,
              style: side,
              icon: const Icon(Icons.skip_previous_rounded),
            ),
          ),
          main,
          if (!mainOnly)
          Align(
            alignment: Alignment.centerRight,
            child: Tooltip(
              message: l.skip,
              // The tooltip would take the long press for itself.
              triggerMode: onNextHeld == null ? null : TooltipTriggerMode.manual,
              child: RawGestureDetector(
                gestures: {
                  if (onNextHeld case final held?)
                    LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
                      () => LongPressGestureRecognizer(duration: const Duration(seconds: 1)),
                      (r) => r.onLongPress = () {
                        unawaited(HapticFeedback.mediumImpact());
                        held();
                      },
                    ),
                },
                child: IconButton(
                  key: const Key('player.next'),
                  onPressed: onNext,
                  style: side,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shown when the workout ends: time, exercises and sets done.
class WorkoutSummaryScreen extends StatelessWidget {
  const WorkoutSummaryScreen({
    super.key,
    required this.log,
    this.onAnotherRound,
    this.records = const [],
    this.changes = const [],
    this.units = UnitSystem.metric,
  });

  final SessionLog log;

  /// Sets that beat the exercise's best so far (see [AppState.newRecords]).
  final List<PerformedSet> records;

  final UnitSystem units;

  /// What the workout can change in the routine; empty asks nothing.
  final List<RoutineChange> changes;

  /// Starts one more round of the same routines; null hides the offer.
  final VoidCallback? onAnotherRound;

  static const _top = 12.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final d = log.activeTime;
    final minutes = '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
    // Confetti only for a workout done to the end, and never when the phone
    // asks for fewer animations. A new record makes a bigger burst.
    final complete = log.sets.isNotEmpty && log.completedExercises >= log.plannedExercises;
    final confetti = complete && !MediaQuery.disableAnimationsOf(context);
    final small = MediaQuery.sizeOf(context).height < 700;
    return Scaffold(
      body: Stack(
        children: [
          if (confetti)
            Positioned.fill(
              child: ConfettiBurst(key: const Key('summary.confetti'), pieces: records.isEmpty ? 50 : 130),
            ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, _top, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AboveRing(
                            taken: _top,
                            child: SizedBox(
                              width: double.infinity,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  WholeWords(l.summaryTitle, style: StillsetFonts.heading(40)),
                                  const SizedBox(height: 8),
                                  Text(log.title, style: StillsetFonts.heading(20)),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${log.completedExercises}/${log.plannedExercises} ${l.statExercises} · '
                                    '${log.workSetCount} ${l.statSets}',
                                    style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // It closes whatever was done: a workout ended early
                          // is done too.
                          FillingRing(
                            key: const Key('summary.ring'),
                            progress: log.sets.isEmpty ? 0 : 1,
                            // On a short phone a question under it would go
                            // unseen.
                            width: small && (changes.isNotEmpty || records.isNotEmpty) ? 170 : FillingRing.maxWidth,
                            colors: RingColors.work,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(minutes, style: StillsetFonts.heading(60)),
                                Text(l.statTime, style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
                              ],
                            ),
                          ),
                          if (log.sets.isEmpty) ...[
                            const SizedBox(height: 24),
                            Text(
                              l.nothingSaved,
                              style: TextStyle(color: StillsetColors.textSecondary),
                            ),
                          ],
                          if (records.isNotEmpty) ...[
                            const SizedBox(height: 28),
                            _RecordsCard(records: records, units: units),
                          ],
                          if (changes.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            RoutineChangesCard(changes: changes, units: units),
                          ],
                          const SizedBox(width: double.infinity, height: 16),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._buttons(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "Chiudi" is the full one, as the workout is over; one more round is
  /// outlined. Side by side, or one above the other with large text.
  List<Widget> _buttons(BuildContext context) {
    final l = context.l10n;
    const size = Size.fromHeight(56);
    const padding = EdgeInsets.symmetric(horizontal: 8);
    final close = FilledButton(
      key: const Key('summary.close'),
      onPressed: () => Navigator.of(context).pop(),
      style: FilledButton.styleFrom(minimumSize: size, padding: padding),
      child: Text(l.close),
    );
    final again = onAnotherRound;
    if (again == null) return [close];
    final round = OutlinedButton.icon(
      key: const Key('summary.anotherRound'),
      onPressed: again,
      icon: const Icon(Icons.replay_rounded),
      style: OutlinedButton.styleFrom(
        minimumSize: size,
        padding: padding,
        foregroundColor: StillsetColors.textPrimary,
        side: BorderSide(color: StillsetColors.textTertiary),
      ),
      label: Text(l.anotherRoundShort),
    );
    if (MediaQuery.textScalerOf(context).scale(14) <= 14 * 1.3) {
      return [
        Row(children: [Expanded(child: round), const SizedBox(width: 10), Expanded(child: close)]),
      ];
    }
    return [
      round,
      const SizedBox(height: 10),
      close,
    ];
  }
}

/// "Nuovo record" with one line per exercise: "Panca piana · 62,5 kg × 8".
class _RecordsCard extends StatelessWidget {
  const _RecordsCard({required this.records, required this.units});

  final List<PerformedSet> records;
  final UnitSystem units;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    String value(PerformedSet s) {
      if (s.duration != null) return Fmt.duration(s.duration!);
      if (s.weightKg != null) return '${fmt.weight(s.weightKg!, units)} × ${s.reps ?? 0}';
      return '${s.reps ?? 0}';
    }

    return Container(
      key: const Key('summary.records'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: StillsetColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: StillsetColors.work.withValues(alpha: 0.5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.emoji_events_rounded, color: StillsetColors.work),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.newRecords(records.length),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: StillsetColors.textPrimary),
                ),
                for (final s in records.take(3))
                  Text(
                    '${s.name} · ${value(s)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                  ),
                if (records.length > 3)
                  Text(
                    l.andMore(records.length - 3),
                    style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _MiniState { ready, work, reps, rest, paused, warmUpDone }

/// The workout minimized: a bar above the tabs with what is going on, the
/// time or the reps, one button, and a line along its bottom edge that fills
/// as the exercise goes on. Tap it to open the workout again,
/// swipe it aside to end the workout.
class _MiniBar extends StatelessWidget {
  const _MiniBar({
    required this.state,
    required this.label,
    required this.title,
    required this.detail,
    required this.value,
    required this.progress,
    required this.onOpen,
    required this.onStop,
    required this.onAction,
  });

  final _MiniState state;
  final String label;
  final String title;
  final String detail;
  final String value;
  final double progress;
  final VoidCallback onOpen;

  /// Asks what to do with the workout, and ends when that is answered.
  final Future<void> Function() onStop;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (Color color, Gradient line) = switch (state) {
      _MiniState.work || _MiniState.reps || _MiniState.warmUpDone => (StillsetColors.work, StillsetGradients.work),
      _MiniState.ready || _MiniState.rest || _MiniState.paused => (StillsetColors.rest, StillsetGradients.rest),
    };
    final (IconData icon, String tooltip, Color buttonColor) = switch (state) {
      _MiniState.ready || _MiniState.work => (Icons.pause_rounded, l.pause, StillsetColors.textPrimary),
      _MiniState.reps => (Icons.check_rounded, l.done, StillsetColors.work),
      _MiniState.rest => (Icons.skip_next_rounded, l.skip, StillsetColors.textPrimary),
      _MiniState.paused => (Icons.play_arrow_rounded, l.resume, StillsetColors.rest),
      _MiniState.warmUpDone => (Icons.play_arrow_rounded, l.start, StillsetColors.work),
    };
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom + HomeTabs.space),
        child: Dismissible(
          key: const Key('player.miniSwipe'),
          // The bar waits aside for the answer, and comes back if the workout
          // goes on. Otherwise the whole screen closes.
          confirmDismiss: (_) async {
            await onStop();
            return false;
          },
          // The margins move too, or a strip of the bar would stay in view.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: PlayerScreen.miniHeight(context),
              child: Material(
                key: const Key('player.mini'),
                color: Color.alphaBlend(color.withValues(alpha: 0.2), StillsetColors.surfaceRaised),
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: color.withValues(alpha: 0.55), width: 1.5),
                ),
                child: InkWell(
                  onTap: onOpen,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 10, 12, 12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    label.toUpperCase(),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: StillsetFonts.label(color: color).copyWith(fontSize: 11),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    detail,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    // The usual grey is too weak on the tint.
                                    style: TextStyle(fontSize: 12, color: StillsetColors.textPrimary.withValues(alpha: 0.75)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(value, key: const Key('player.miniValue'), style: StillsetFonts.heading(24, weight: FontWeight.w600)),
                            const SizedBox(width: 10),
                            IconButton(
                              key: const Key('player.miniAction'),
                              tooltip: tooltip,
                              onPressed: onAction,
                              style: IconButton.styleFrom(
                                backgroundColor: buttonColor,
                                foregroundColor: StillsetColors.background,
                                fixedSize: const Size(44, 44),
                              ),
                              icon: Icon(icon, size: 26),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        // The outline covers part of it.
                        height: 5.5,
                        child: LayoutBuilder(
                          builder: (context, c) => Stack(
                            children: [
                              Positioned.fill(child: ColoredBox(color: StillsetColors.background.withValues(alpha: 0.45))),
                              Container(
                                width: c.maxWidth * progress.clamp(0.0, 1.0),
                                decoration: BoxDecoration(gradient: line),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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

/// A tab on the right edge, level with the ring. A tap slides out a narrow
/// panel with the calories (and later more, like the heart rate) that fits
/// in the margin beside the ring, so it never covers the timer. A tap, not a
/// swipe: swiping from the edge is the phone's back gesture.
class _StatsPanel extends StatelessWidget {
  const _StatsPanel({required this.open, required this.kcal, required this.onToggle});

  final bool open;

  /// Null without an estimate: the panel then stays closed.
  final int? kcal;
  final VoidCallback onToggle;

  static const tabHeight = 76.0;
  static const height = 96.0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const radius = BorderRadius.horizontal(left: Radius.circular(16));
    final open = this.open && kcal != null;
    return Material(
      color: open ? StillsetColors.surface : StillsetColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: StillsetColors.border),
      ),
      child: InkWell(
        key: const Key('player.stats'),
        borderRadius: radius,
        onTap: onToggle,
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.centerRight,
          child: open
              ? SizedBox(
                  width: 56,
                  height: height,
                  child: Tooltip(
                    message: l.caloriesEstimated,
                    child: Column(
                      key: const Key('player.kcal'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.local_fire_department_rounded, size: 18, color: StillsetColors.amber),
                        const SizedBox(height: 2),
                        Text('$kcal', style: StillsetFonts.heading(20)),
                        Text('kcal', style: TextStyle(fontSize: 11, color: StillsetColors.textSecondary)),
                      ],
                    ),
                  ),
                )
              : Semantics(
                  label: l.caloriesEstimated,
                  button: true,
                  child: SizedBox(
                    width: 20,
                    height: tabHeight,
                    child: Icon(Icons.chevron_left_rounded, size: 18, color: StillsetColors.textSecondary),
                  ),
                ),
        ),
      ),
    );
  }
}
