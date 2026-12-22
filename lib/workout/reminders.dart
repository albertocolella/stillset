import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../models/week_plan.dart';
import 'session_log.dart';

/// One "È ora di allenarti" notification: when, and the day's routines.
class PlannedReminder {
  const PlannedReminder({required this.at, required this.routineNames});

  final DateTime at;
  final List<String> routineNames;

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder && other.at == at && listEquals(other.routineNames, routineNames);

  @override
  int get hashCode => Object.hash(at, Object.hashAll(routineNames));

  @override
  String toString() => 'PlannedReminder($at, $routineNames)';
}

/// The reminders of the next [days] days, from today. A day gets one when it
/// has routines and a reminder time that is still ahead; today's is skipped
/// once a workout is done.
List<PlannedReminder> upcomingReminders({
  required WeekPlan plan,
  required List<SessionLog> sessions,
  required String? Function(String routineId) routineName,
  required DateTime now,
  int days = 7,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final trainedToday = sessions.any((s) =>
      s.startedAt.year == today.year && s.startedAt.month == today.month && s.startedAt.day == today.day);
  return [
    for (var d = 0; d < days; d++)
      if (_reminderOn(plan, DateTime(today.year, today.month, today.day + d), now, skip: d == 0 && trainedToday)
          case final r?)
        PlannedReminder(
          at: r.$1,
          routineNames: [for (final id in r.$2.routineIds) ?routineName(id)],
        ),
  ];
}

(DateTime, DayPlan)? _reminderOn(WeekPlan plan, DateTime date, DateTime now, {required bool skip}) {
  final day = plan.forDate(date);
  final minutes = day.reminder;
  if (skip || day.isRest || minutes == null) return null;
  final at = DateTime(date.year, date.month, date.day, minutes ~/ 60, minutes % 60);
  return at.isAfter(now) ? (at, day) : null;
}

/// Keeps the scheduled reminders in step with the plan.
abstract class WorkoutReminders {
  /// Replaces every scheduled reminder with [reminders].
  Future<void> sync(List<PlannedReminder> reminders, AppLocalizations l10n);

  /// Asks for the notification permission; called when a reminder is set.
  Future<void> askPermission();
}

class NoReminders implements WorkoutReminders {
  const NoReminders();
  @override
  Future<void> sync(List<PlannedReminder> reminders, AppLocalizations l10n) async {}
  @override
  Future<void> askPermission() async {}
}

class LocalWorkoutReminders implements WorkoutReminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  /// Ids 300–306, one per day ahead; the workout alerts use 1 and 100–119.
  static const _firstId = 300;
  static const _maxDays = 7;

  Future<bool> _prepare() async {
    if (_ready) return true;
    try {
      tzdata.initializeTimeZones();
      try {
        await _init('@drawable/ic_stat_stillset');
      } catch (_) {
        await _init('@mipmap/ic_launcher');
      }
      _ready = true;
    } catch (e) {
      debugPrint('Workout reminders unavailable: $e');
    }
    return _ready;
  }

  Future<void> _init(String icon) => _plugin.initialize(
        settings: InitializationSettings(
          android: AndroidInitializationSettings(icon),
          iOS: const DarwinInitializationSettings(requestAlertPermission: false),
        ),
      );

  @override
  Future<void> askPermission() async {
    if (!await _prepare()) return;
    try {
      await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  @override
  Future<void> sync(List<PlannedReminder> reminders, AppLocalizations l10n) async {
    if (!await _prepare()) return;
    try {
      for (var i = 0; i < _maxDays; i++) {
        await _plugin.cancel(id: _firstId + i);
      }
      final details = NotificationDetails(
        android: AndroidNotificationDetails(
          'workout_reminder',
          l10n.reminderChannel,
          channelDescription: l10n.reminderChannelDescription,
          importance: Importance.defaultImportance,
          color: const Color(0xFFB5F23D),
        ),
        iOS: const DarwinNotificationDetails(),
      );
      var id = _firstId;
      for (final r in reminders.take(_maxDays)) {
        await _plugin.zonedSchedule(
          id: id++,
          title: l10n.reminderTitle,
          body: r.routineNames.join(' · '),
          scheduledDate: tz.TZDateTime.from(r.at.toUtc(), tz.UTC),
          notificationDetails: details,
          // A few minutes late is fine for a reminder; no exact alarm needed.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Workout reminders not scheduled: $e');
    }
  }
}
