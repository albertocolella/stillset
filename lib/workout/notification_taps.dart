import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';

import '../data/local_store.dart';
import '../l10n/app_localizations.dart';
import '../models/routine.dart';
import 'rest_alerts.dart';
import 'workout_engine.dart';
import 'workout_taps.dart';

/// Sets the notification plugin up. Always from here: the plugin keeps only
/// the handlers of the last call.
Future<void> initNotifications(FlutterLocalNotificationsPlugin plugin, {bool askOnIos = true}) async {
  Future<void> init(String icon) => plugin.initialize(
        settings: InitializationSettings(
          android: AndroidInitializationSettings(icon),
          iOS: DarwinInitializationSettings(requestAlertPermission: askOnIos),
        ),
        onDidReceiveNotificationResponse: (response) => onAppOpenedByTap?.call(response),
        onDidReceiveBackgroundNotificationResponse: onWorkoutButton,
      );
  try {
    await init('@drawable/ic_stat_stillset');
  } catch (e) {
    // A missing icon makes every notification fail; the app icon is always
    // there.
    debugPrint('Notification icon unavailable, using the app icon: $e');
    await init('@mipmap/ic_launcher');
  }
}

/// Told about taps that bring the app to the front while it is alive.
void Function(NotificationResponse response)? onAppOpenedByTap;

// ---- The workout's buttons ----
//
// Android delivers them to a small Dart program of their own, also with the
// screen off or after it has closed the app. If the workout screen is alive it
// does the work, so there is only one timer; otherwise the saved workout is
// moved on from here.

const _portName = 'stillset.workoutTaps';

/// How long the workout screen has to answer. After that it ignores the tap,
/// so the same one is never done twice.
const _answerWithin = Duration(seconds: 2);

/// The workout screen's end: hears the taps while it is alive.
class WorkoutTapListener {
  WorkoutTapListener(this.onTap) {
    // A port left by an app closed by the system would swallow the taps.
    IsolateNameServer.removePortNameMapping(_portName);
    IsolateNameServer.registerPortWithName(_port.sendPort, _portName);
    _port.listen((message) {
      final [String? action, String? stepKey, int sentAt, SendPort answer] = message as List;
      final late = DateTime.now().millisecondsSinceEpoch - sentAt >= _answerWithin.inMilliseconds;
      final tap = WorkoutTap.parse(action, stepKey);
      if (late || tap == null) return;
      answer.send(true);
      onTap(tap);
    });
  }

  final void Function(WorkoutTap tap) onTap;
  final _port = ReceivePort();

  void close() {
    if (IsolateNameServer.lookupPortByName(_portName) == _port.sendPort) {
      IsolateNameServer.removePortNameMapping(_portName);
    }
    _port.close();
  }
}

/// Hands [tap] to the workout screen. False when there is none.
Future<bool> sendToWorkoutScreen(WorkoutTap tap) async {
  final screen = IsolateNameServer.lookupPortByName(_portName);
  if (screen == null) return false;
  final answer = ReceivePort();
  screen.send([tap.action.name, tap.stepKey, DateTime.now().millisecondsSinceEpoch, answer.sendPort]);
  try {
    await answer.first.timeout(_answerWithin);
    return true;
  } on TimeoutException {
    return false;
  } finally {
    answer.close();
  }
}

Future<void> _queue = Future.value();

/// Where Android delivers the buttons; one at a time, in order.
@pragma('vm:entry-point')
void onWorkoutButton(NotificationResponse response) {
  final tap = WorkoutTap.parse(response.actionId, response.payload);
  if (tap == null) return;
  _queue = _queue.then((_) async {
    try {
      if (await sendToWorkoutScreen(tap)) return;
      DartPluginRegistrant.ensureInitialized();
      final alerts = LocalRestAlerts();
      await alerts.prepare(ask: false);
      await tapWithoutApp(
        tap,
        store: LocalStore(await getApplicationSupportDirectory()),
        alerts: alerts,
        now: DateTime.now(),
      );
    } catch (e) {
      debugPrint('Notification button failed: $e');
    }
  });
}

/// Marks a saved workout that goes on from its notification, with no app
/// behind: opened again, the app joins it where it is (see HomeShell).
const _fromNotification = 'from_notification';
bool goesOnFromNotification(Map<String, Object?> json) => json[_fromNotification] == true;

/// What a notification needs to be written without the app: the language and
/// the exercises' names in it.
Map<String, Object?> notificationWords(AppLocalizations l10n, Map<String, String> names) =>
    {'language': l10n.localeName, 'names': names};

/// Does what [tap] says on the workout saved in [store], then brings alerts
/// and notification in step with it.
Future<void> tapWithoutApp(
  WorkoutTap tap, {
  required LocalStore store,
  required RestAlerts alerts,
  required DateTime now,
}) async {
  final json = await store.loadActiveWorkout();
  if (json == null) return alerts.cancelAll();
  final engine = WorkoutEngine.fromJson(json, running: true);
  final l10n = lookupAppLocalizations(Locale(json['language'] as String? ?? 'en'));
  final names = (json['names'] as Map? ?? const {}).cast<String, String>();
  String name(RoutineExercise e) => names[e.exerciseId] ?? e.name;

  tap.apply(engine, now);
  await store.saveActiveWorkout({
    ...engine.toJson(now),
    ...notificationWords(l10n, names),
    _fromNotification: true,
  });
  if (engine.isFinished) return alerts.showFinished(l10n);
  await alerts.schedule(engine.upcomingAlerts(now, name: name), l10n);
  await alerts.showOngoing(ongoingWorkout(engine, now, l10n, name), l10n);
}
