import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the phone still has to allow for the workout's alerts.
enum AlertPermission {
  /// Showing notifications, asked by Android 13 and later.
  notifications,

  /// Alerts at the exact second: "Alarms & reminders", off by default from
  /// Android 14. Without it they may come late.
  exactAlarms,
}

/// The permissions behind the alerts of a workout in the background, and
/// whether the person has already been asked for them.
abstract class AlertPermissions {
  const AlertPermissions();

  /// The ones missing, in the order in which to ask for them.
  Future<List<AlertPermission>> missing();

  /// Android's own request for notifications; whether they are allowed now.
  /// After two refusals Android answers no without showing it.
  Future<bool> askNotifications();

  /// Opens the phone's settings where [permission] is turned on. For exact
  /// alarms it ends when the person comes back.
  Future<void> openSettings(AlertPermission permission);

  static const _askedKey = 'asked_alerts';
  static const _askedExactKey = 'asked_exact_alarms';

  /// Whether [permission] has been asked for: once is enough, later it is up
  /// to Profilo.
  static Future<bool> asked(AlertPermission permission) async {
    try {
      return await SharedPreferencesAsync().getBool(_key(permission)) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> setAsked(AlertPermission permission) async {
    try {
      await SharedPreferencesAsync().setBool(_key(permission), true);
    } catch (e) {
      debugPrint('Could not save that $permission was asked: $e');
    }
  }

  static String _key(AlertPermission p) => p == AlertPermission.notifications ? _askedKey : _askedExactKey;
}

class LocalAlertPermissions extends AlertPermissions {
  const LocalAlertPermissions();

  AndroidFlutterLocalNotificationsPlugin? get _android => FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<List<AlertPermission>> missing() async {
    try {
      final android = _android;
      return [
        if (!(await android?.areNotificationsEnabled() ?? true)) AlertPermission.notifications,
        if (!(await android?.canScheduleExactNotifications() ?? true)) AlertPermission.exactAlarms,
      ];
    } catch (e) {
      debugPrint('Alert permissions unavailable: $e');
    }
    return const [];
  }

  @override
  Future<bool> askNotifications() async {
    try {
      return await _android?.requestNotificationsPermission() ?? true;
    } catch (e) {
      debugPrint('Notification request unavailable: $e');
      return false;
    }
  }

  @override
  Future<void> openSettings(AlertPermission permission) async {
    try {
      switch (permission) {
        case AlertPermission.notifications:
          await _android?.openAppNotificationSettings();
        case AlertPermission.exactAlarms:
          await _android?.requestExactAlarmsPermission();
      }
    } catch (e) {
      debugPrint('Settings for $permission unavailable: $e');
    }
  }
}
