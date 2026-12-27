import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/app_localizations.dart';
import '../models/week_plan.dart';
import 'notification_taps.dart';
import 'rest_alerts.dart' show notificationColor;
import 'resume.dart';
import 'session_log.dart';

/// One "È ora di allenarti" notification: when, and the day's routines.
class PlannedReminder {
  const PlannedReminder({required this.at, required this.routineNames, this.asks = false});

  final DateTime at;
  final List<String> routineNames;

  /// That day starts with "Da dove riprendi?" instead of its routines.
  final bool asks;

  @override
  bool operator ==(Object other) =>
      other is PlannedReminder && other.at == at && other.asks == asks && listEquals(other.routineNames, routineNames);

  @override
  int get hashCode => Object.hash(at, asks, Object.hashAll(routineNames));

  @override
  String toString() => 'PlannedReminder($at, $routineNames)';
}

/// The reminders of the next [days] days, from today. A day gets one when it
/// has routines and a reminder time that is still ahead; today's is skipped
/// once a workout is done. Days of pause get none: with a pause ahead the
/// count goes on past it, so that the day training starts again has its own.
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
  final back = plan.pauseFrom(now)?.back;
  final last = back == null ? today : DateTime(back.year, back.month, back.day);
  final end = DateTime(last.year, last.month, last.day + days);
  return [
    for (var d = 0; DateTime(today.year, today.month, today.day + d).isBefore(end); d++)
      if (_reminderOn(plan, DateTime(today.year, today.month, today.day + d), now, skip: d == 0 && trainedToday)
          case final r?)
        PlannedReminder(
          at: r.$1,
          routineNames: [for (final id in r.$2.routineIds) ?routineName(id)],
          asks: resumeOn(r.$1, plan: plan, sessions: sessions)?.asks ?? false,
        ),
  ];
}

(DateTime, DayPlan)? _reminderOn(WeekPlan plan, DateTime date, DateTime now, {required bool skip}) {
  final day = plan.dueOn(date);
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

  /// The day whose reminder opened the app with "Inizia", if one did. Told
  /// only once.
  Future<DateTime?> takeStart();

  /// Called with the day when "Inizia" brings back an app already open; null
  /// to stop.
  set onStart(void Function(DateTime day)? onStart);
}

class NoReminders implements WorkoutReminders {
  const NoReminders();
  @override
  Future<void> sync(List<PlannedReminder> reminders, AppLocalizations l10n) async {}
  @override
  Future<void> askPermission() async {}
  @override
  Future<DateTime?> takeStart() async => null;
  @override
  set onStart(void Function(DateTime day)? onStart) {}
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
      await initNotifications(_plugin, askOnIos: false);
      _ready = true;
    } catch (e) {
      debugPrint('Workout reminders unavailable: $e');
    }
    return _ready;
  }

  static const _startAction = 'startDay';

  /// The app may build its screens again while the tap that opened it is
  /// still the same.
  static bool _startTaken = false;

  static DateTime? _dayToStart(NotificationResponse? response) =>
      response?.actionId == _startAction ? DateTime.tryParse(response?.payload ?? '') : null;

  @override
  Future<DateTime?> takeStart() async {
    if (_startTaken) return null;
    _startTaken = true;
    try {
      return _dayToStart((await _plugin.getNotificationAppLaunchDetails())?.notificationResponse);
    } catch (_) {
      return null;
    }
  }

  @override
  set onStart(void Function(DateTime day)? onStart) => onAppOpenedByTap = onStart == null
      ? null
      : (response) {
          final day = _dayToStart(response);
          if (day != null) onStart(day);
        };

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
          color: notificationColor,
          actions: [AndroidNotificationAction(_startAction, l10n.start, showsUserInterface: true)],
        ),
        iOS: const DarwinNotificationDetails(),
      );
      var id = _firstId;
      for (final r in reminders.take(_maxDays)) {
        await _plugin.zonedSchedule(
          id: id++,
          title: l10n.reminderTitle,
          body: r.asks ? l10n.resumeReminder : r.routineNames.join(' · '),
          payload: DateTime(r.at.year, r.at.month, r.at.day).toIso8601String(),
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
