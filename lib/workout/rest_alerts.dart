import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../theme/stillset_theme.dart';
import 'workout_engine.dart';

/// The lime of every notification's icon. One colour is enough: on a light
/// background Android darkens it by itself until it stands out.
const notificationColor = StillsetColors.work;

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
}

class LocalRestAlerts implements RestAlerts {
  LocalRestAlerts();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _exact = false;


  Future<void> _init(String icon) => _plugin.initialize(
        settings: InitializationSettings(
          android: AndroidInitializationSettings(icon),
          iOS: const DarwinInitializationSettings(),
        ),
      );

  @override
  Future<void> prepare({bool ask = true}) async {
    if (_ready) return;
    try {
      tzdata.initializeTimeZones();
      try {
        await _init('@drawable/ic_stat_stillset');
      } catch (e) {
        // A missing icon makes every notification fail; the app icon is
        // always there.
        debugPrint('Notification icon unavailable, using the app icon: $e');
        await _init('@mipmap/ic_launcher');
      }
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

  @override
  Future<void> schedule(List<UpcomingAlert> alerts, AppLocalizations l10n) async {
    if (!_ready) return;
    // The person may have allowed exact alerts since the app started.
    await canAlertOnTime();
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'rest_end',
        l10n.restChannel,
        channelDescription: l10n.restChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        category: AndroidNotificationCategory.alarm,
        color: notificationColor,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    var id = 100;
    for (final a in alerts.take(20)) {
      final (title, body) = alertTexts(a, l10n);
      await _plugin.zonedSchedule(
        id: id++,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(a.at.toUtc(), tz.UTC),
        notificationDetails: details,
        androidScheduleMode:
            _exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    // Only this workout's alerts: the daily reminders stay.
    if (!_ready) return;
    for (var id = 100; id < 120; id++) {
      await _plugin.cancel(id: id);
    }
    await _plugin.cancel(id: _ongoingId);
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
            color: notificationColor,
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
