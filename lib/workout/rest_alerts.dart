import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import 'notification_taps.dart';
import 'workout_engine.dart';
import 'workout_taps.dart';

/// The work colour, on every notification's icon. One colour is enough: on a light
/// background Android darkens it by itself until it stands out.
Color get notificationColor => StillsetColors.work;

/// Tells the person the workout moved on while the app is in the
/// background: a set starts, a rest starts, or the workout ends. Alerts are
/// scheduled in advance when the app leaves the screen and cancelled when it
/// comes back, where the screen itself gives the signal.
abstract class RestAlerts {
  /// Sets the alerts up; with [ask], also asks for the notification
  /// permission.
  Future<void> prepare({bool ask = true});

  /// Texts come from [l10n], the app's current language.
  Future<void> schedule(List<UpcomingAlert> alerts, AppLocalizations l10n);
  Future<void> cancelAll();

  /// Whether alerts can come at the exact second. Android 14 and later ask
  /// the person to allow "Alarms & reminders" first; without it they may
  /// come late.
  Future<bool> canAlertOnTime();

  /// Opens the system page where the person allows exact alerts.
  Future<void> askToAlertOnTime();

  /// Shows or updates the notification that stays while a workout runs in
  /// the background. Texts are already translated.
  Future<void> showOngoing(OngoingWorkout workout, AppLocalizations l10n);
  Future<void> cancelOngoing();

  /// Says that the workout is over, in place of everything else: for one
  /// ended with a button, which no alert was scheduled for.
  Future<void> showFinished(AppLocalizations l10n);

  /// Sends the taps on the notifications' buttons to [onTap], until
  /// [stopListening] with the same one.
  void listen(void Function(WorkoutTap tap) onTap);
  void stopListening(void Function(WorkoutTap tap) onTap);
}

/// What the ongoing notification shows: the current step, and a timer that
/// counts down to [countdownTo] or up from [countUpFrom].
class OngoingWorkout {
  const OngoingWorkout({
    required this.title,
    required this.body,
    required this.stepKey,
    required this.actions,
    this.countdownTo,
    this.countUpFrom,
  });

  final String title;
  final String body;
  final DateTime? countdownTo;
  final DateTime? countUpFrom;

  /// The buttons, and the step they are about.
  final String stepKey;
  final List<WorkoutAction> actions;
}

/// The ongoing notification for [engine] at [now]; [name] is what to call an
/// exercise in the app's language. The workout must not be over.
OngoingWorkout ongoingWorkout(
  WorkoutEngine engine,
  DateTime now,
  AppLocalizations l,
  String Function(RoutineExercise e) name,
) {
  final step = engine.step!;
  final e = engine.exercises[step.exerciseIndex].exercise;
  final paused = engine.isPaused;
  final left = engine.remaining(now);
  final countdownTo = paused || left == null ? null : now.add(left);
  final (title, body) = switch (step.kind) {
    StepKind.ready => (name(e), l.ready),
    StepKind.work => (name(e), l.setOfLong(step.setIndex + 1, e.sets.length)),
    StepKind.restSet => (l.rest, l.ongoingThen(l.nextSetOf(name(e), step.setIndex + 1))),
    StepKind.restExercise => (l.rest, l.ongoingThen(name(e))),
    StepKind.warmUpDone => (l.warmUpDoneTitle, l.warmUpDoneQuestion),
  };
  return OngoingWorkout(
    title: title,
    body: paused && !engine.isWarmUpDone ? '${l.paused} · $body' : body,
    countdownTo: countdownTo,
    countUpFrom: paused || countdownTo != null || engine.isWarmUpDone ? null : now.subtract(engine.activeTime(now)),
    stepKey: engine.stepKey(engine.stepIndex),
    actions: actionsFor(step.kind, timed: step.isTimed, paused: paused),
  );
}

/// The buttons under a background alert.
List<WorkoutAction> alertActions(UpcomingAlert a) => switch (a.kind) {
      AlertKind.work => actionsFor(StepKind.work, timed: a.lasts != null),
      AlertKind.rest => actionsFor(StepKind.restSet, timed: true),
      AlertKind.warmUpDone => actionsFor(StepKind.warmUpDone, timed: false),
      AlertKind.finished => const [],
    };

String actionLabel(WorkoutAction action, AppLocalizations l) => switch (action) {
      WorkoutAction.pause => l.pause,
      WorkoutAction.resume => l.resume,
      WorkoutAction.done => l.done,
      WorkoutAction.skip => l.skip,
      WorkoutAction.start => l.start,
    };

/// The title and body of a background alert, in the app's language.
(String, String) alertTexts(UpcomingAlert a, AppLocalizations l) {
  switch (a.kind) {
    case AlertKind.work:
      final set = a.setNumber != null && a.setCount != null && a.setCount! > 1
          ? l.setOfLong(a.setNumber!, a.setCount!)
          : null;
      return (a.exerciseName, set == null ? l.alertWorkBody : '$set · ${l.alertWorkBody.toLowerCase()}');
    case AlertKind.rest:
      final next = a.setNumber == null ? a.exerciseName : l.nextSetOf(a.exerciseName, a.setNumber!);
      final length = a.restLength == null ? '' : ' ${_clock(a.restLength!)}';
      return ('${l.rest}$length', l.ongoingThen(next));
    case AlertKind.warmUpDone:
      return (l.warmUpDoneTitle, l.alertWarmUpDoneBody);
    case AlertKind.finished:
      return (l.alertFinishedTitle, l.alertFinishedBody);
  }
}

String _clock(Duration d) => '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// Does nothing; used in tests.
class SilentRestAlerts implements RestAlerts {
  const SilentRestAlerts();

  @override
  Future<void> prepare({bool ask = true}) async {}

  @override
  Future<void> schedule(List<UpcomingAlert> alerts, AppLocalizations l10n) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<bool> canAlertOnTime() async => true;

  @override
  Future<void> askToAlertOnTime() async {}

  @override
  Future<void> showOngoing(OngoingWorkout workout, AppLocalizations l10n) async {}

  @override
  Future<void> cancelOngoing() async {}

  @override
  Future<void> showFinished(AppLocalizations l10n) async {}

  @override
  void listen(void Function(WorkoutTap tap) onTap) {}

  @override
  void stopListening(void Function(WorkoutTap tap) onTap) {}
}

class LocalRestAlerts implements RestAlerts {
  LocalRestAlerts();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _exact = false;

  WorkoutTapListener? _taps;

  /// One change at a time, in order: a schedule still being written when the
  /// app comes back must not outlive the [cancelAll] that follows.
  Future<void> _changes = Future.value();
  Future<void> _inOrder(Future<void> Function() change) => _changes = _changes.then((_) => change()).catchError((
        Object e,
      ) {
        debugPrint('Workout notifications failed: $e');
      });

  @override
  void listen(void Function(WorkoutTap tap) onTap) {
    _taps?.close();
    _taps = WorkoutTapListener(onTap);
  }

  @override
  void stopListening(void Function(WorkoutTap tap) onTap) {
    if (_taps?.onTap != onTap) return;
    _taps?.close();
    _taps = null;
  }

  @override
  Future<void> prepare({bool ask = true}) async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      await initNotifications(_plugin);
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      if (ask) await android?.requestNotificationsPermission();
      _exact = await android?.canScheduleExactNotifications() ?? true;
      _ready = true;
    } catch (e) {
      // Without notifications the workout still runs; only the background
      // alert is lost.
      debugPrint('Rest alerts unavailable: $e');
    }
  }

  /// A notification always gets a time limit: on Android 14 and earlier one
  /// without it would be removed by the limit of the previous one with the
  /// same id.
  static const _longest = Duration(hours: 24);

  /// The end of the step that a notification is about, when the next alert
  /// takes its place. A little later, so the new one is there first. Without
  /// exact alarms the next alert may be late, and this one must stay.
  int _timeout(Duration? left) =>
      (left == null || !_exact ? _longest : left + const Duration(seconds: 2)).inMilliseconds;

  List<AndroidNotificationAction> _buttons(List<WorkoutAction> actions, AppLocalizations l10n) => [
        for (final a in actions)
          // The notification is replaced once the tap is done.
          AndroidNotificationAction(a.name, actionLabel(a, l10n), cancelNotification: false),
      ];

  NotificationDetails _alertDetails(AppLocalizations l10n, {List<WorkoutAction> actions = const [], Duration? lasts}) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          'rest_end',
          l10n.restChannel,
          channelDescription: l10n.restChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.alarm,
          color: notificationColor,
          timeoutAfter: _timeout(lasts),
          actions: _buttons(actions, l10n),
        ),
        iOS: const DarwinNotificationDetails(),
      );

  /// The scheduled alerts and the ones already shown.
  static const _firstAlert = 100;
  static const _maxAlerts = 20;

  @override
  Future<void> schedule(List<UpcomingAlert> alerts, AppLocalizations l10n) => _inOrder(() async {
        if (!_ready) return;
        await _cancelAlerts();
        // The person may have allowed exact alerts since the app started.
        await canAlertOnTime();
        var id = _firstAlert;
        for (final a in alerts.take(_maxAlerts)) {
          final (title, body) = alertTexts(a, l10n);
          await _plugin.zonedSchedule(
            id: id++,
            title: title,
            body: body,
            payload: a.stepKey,
            scheduledDate: tz.TZDateTime.from(a.at.toUtc(), tz.UTC),
            notificationDetails: _alertDetails(l10n, actions: alertActions(a), lasts: a.lasts),
            androidScheduleMode:
                _exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      });

  /// Only this workout's alerts: the daily reminders stay.
  Future<void> _cancelAlerts() async {
    for (var id = _firstAlert; id < _firstAlert + _maxAlerts; id++) {
      await _plugin.cancel(id: id);
    }
  }

  @override
  Future<void> cancelAll() => _inOrder(() async {
        if (!_ready) return;
        await _cancelAlerts();
        await _plugin.cancel(id: _ongoingId);
      });

  @override
  Future<void> cancelOngoing() => _inOrder(() async {
        if (_ready) await _plugin.cancel(id: _ongoingId);
      });

  @override
  Future<void> showFinished(AppLocalizations l10n) async {
    await cancelAll();
    await _inOrder(() async {
      if (!_ready) return;
      final (title, body) = alertTexts(UpcomingAlert(at: DateTime.now(), kind: AlertKind.finished), l10n);
      await _plugin.show(id: _firstAlert, title: title, body: body, notificationDetails: _alertDetails(l10n));
    });
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<bool> canAlertOnTime() async {
    if (!_ready) return true;
    try {
      _exact = await _android?.canScheduleExactNotifications() ?? true;
    } catch (_) {}
    return _exact;
  }

  @override
  Future<void> askToAlertOnTime() async {
    try {
      await _android?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Exact alarm settings unavailable: $e');
    }
  }

  static const _ongoingId = 1;

  @override
  Future<void> showOngoing(OngoingWorkout workout, AppLocalizations l10n) => _inOrder(() async {
        if (!_ready) return;
        final when = workout.countdownTo ?? workout.countUpFrom;
        await _plugin.show(
          id: _ongoingId,
          title: workout.title,
          body: workout.body,
          payload: workout.stepKey,
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'workout_ongoing',
              l10n.ongoingChannel,
              channelDescription: l10n.ongoingChannelDescription,
              importance: Importance.low,
              priority: Priority.low,
              category: AndroidNotificationCategory.workout,
              color: notificationColor,
              ongoing: true,
              autoCancel: false,
              onlyAlertOnce: true,
              silent: true,
              showWhen: when != null,
              when: when?.millisecondsSinceEpoch,
              usesChronometer: when != null,
              chronometerCountDown: workout.countdownTo != null,
              timeoutAfter: _timeout(workout.countdownTo?.difference(DateTime.now())),
              actions: _buttons(workout.actions, l10n),
            ),
            iOS: const DarwinNotificationDetails(presentSound: false),
          ),
        );
      });
}
