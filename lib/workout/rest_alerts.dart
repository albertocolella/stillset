import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import 'workout_engine.dart';

/// Tells the person a rest is over while the app is in the background.
/// Alerts are scheduled in advance when the app leaves the screen and
/// cancelled when it comes back, where the screen itself gives the signal.
abstract class RestAlerts {
  Future<void> prepare();
  /// Texts come from [l10n], the app's current language.
  Future<void> schedule(List<UpcomingAlert> alerts, AppLocalizations l10n);
  Future<void> cancelAll();

  /// Shows or updates the notification that stays while a workout runs in
  /// the background. Texts are already translated.
  Future<void> showOngoing(OngoingWorkout workout, AppLocalizations l10n);
}

/// What the ongoing notification shows: the current step, and a timer that
/// counts down to [countdownTo] or up from [countUpFrom].
class OngoingWorkout {
  const OngoingWorkout({required this.title, required this.body, this.countdownTo, this.countUpFrom});

  final String title;
  final String body;
  final DateTime? countdownTo;
  final DateTime? countUpFrom;
}

/// Does nothing; used in tests.
class SilentRestAlerts implements RestAlerts {
  const SilentRestAlerts();

  @override
  Future<void> prepare() async {}

  @override
  Future<void> schedule(List<UpcomingAlert> alerts, AppLocalizations l10n) async {}

  @override
  Future<void> cancelAll() async {}

  @override
  Future<void> showOngoing(OngoingWorkout workout, AppLocalizations l10n) async {}
}

class LocalRestAlerts implements RestAlerts {
  LocalRestAlerts();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _exact = false;


  /// Sets up the plugin and asks for the notification permission once.
  @override
  Future<void> prepare() async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
      _exact = await android?.canScheduleExactNotifications() ?? true;
      _ready = true;
    } catch (e) {
      // Without notifications the workout still runs; only the background
      // alert is lost.
      debugPrint('Rest alerts unavailable: $e');
    }
  }

  @override
  Future<void> schedule(List<UpcomingAlert> alerts, AppLocalizations l10n) async {
    if (!_ready) return;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'rest_end',
        l10n.restChannel,
        channelDescription: l10n.restChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    var id = 100;
    for (final a in alerts.take(20)) {
      await _plugin.zonedSchedule(
        id: id++,
        title: l10n.restOverTitle,
        body: l10n.restOverBody(
          a.setNumber == null ? a.exerciseName : l10n.nextSetOf(a.exerciseName, a.setNumber!),
        ),
        scheduledDate: tz.TZDateTime.from(a.at.toUtc(), tz.UTC),
        notificationDetails: details,
        androidScheduleMode:
            _exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    if (_ready) await _plugin.cancelAll();
  }

  static const _ongoingId = 1;

  @override
  Future<void> showOngoing(OngoingWorkout workout, AppLocalizations l10n) async {
    if (!_ready) return;
    final when = workout.countdownTo ?? workout.countUpFrom;
    try {
      await _plugin.show(
        id: _ongoingId,
        title: workout.title,
        body: workout.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'workout_ongoing',
            l10n.ongoingChannel,
            channelDescription: l10n.ongoingChannelDescription,
            importance: Importance.low,
            priority: Priority.low,
            category: AndroidNotificationCategory.workout,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            silent: true,
            showWhen: when != null,
            when: when?.millisecondsSinceEpoch,
            usesChronometer: when != null,
            chronometerCountDown: workout.countdownTo != null,
          ),
          iOS: const DarwinNotificationDetails(presentSound: false),
        ),
      );
    } catch (e) {
      debugPrint('Ongoing notification failed: $e');
    }
  }
}
