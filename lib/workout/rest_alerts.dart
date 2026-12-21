import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'workout_engine.dart';

/// Tells the person a rest is over while the app is in the background.
/// Alerts are scheduled in advance when the app leaves the screen and
/// cancelled when it comes back, where the screen itself gives the signal.
abstract class RestAlerts {
  Future<void> prepare();
  Future<void> schedule(List<UpcomingAlert> alerts);
  Future<void> cancelAll();
}

/// Does nothing; used in tests.
class SilentRestAlerts implements RestAlerts {
  const SilentRestAlerts();

  @override
  Future<void> prepare() async {}

  @override
  Future<void> schedule(List<UpcomingAlert> alerts) async {}

  @override
  Future<void> cancelAll() async {}
}

class LocalRestAlerts implements RestAlerts {
  LocalRestAlerts();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _exact = false;

  static const _channel = AndroidNotificationDetails(
    'rest_end',
    'Fine recupero',
    channelDescription: 'Avvisa quando il recupero è finito',
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.alarm,
  );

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
  Future<void> schedule(List<UpcomingAlert> alerts) async {
    if (!_ready) return;
    var id = 100;
    for (final a in alerts.take(20)) {
      await _plugin.zonedSchedule(
        id: id++,
        title: 'Recupero finito',
        body: 'Tocca a: ${a.next}',
        scheduledDate: tz.TZDateTime.from(a.at.toUtc(), tz.UTC),
        notificationDetails: const NotificationDetails(android: _channel, iOS: DarwinNotificationDetails()),
        androidScheduleMode:
            _exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  @override
  Future<void> cancelAll() async {
    if (_ready) await _plugin.cancelAll();
  }
}
