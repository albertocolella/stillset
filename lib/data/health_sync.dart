import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:health/health.dart';

import '../workout/session_log.dart';

/// Whether the phone can take workouts.
enum HealthAvailability {
  ready,

  /// Health Connect must be installed or updated from the Play Store first.
  needsInstall,

  /// Not on this phone at all (old Android, or not Android).
  unavailable,
}

/// Sends finished workouts to the phone's health app: Health Connect on
/// Android. Every write uses the session id, so sending a workout again never
/// adds a copy.
abstract class HealthSync {
  /// False where there is nothing to connect to; the setting is then hidden.
  bool get supported;
  Future<HealthAvailability> availability();

  /// Opens the Play Store page of Health Connect.
  Future<void> install();

  /// Asks for permission to write workouts; true when it was given.
  Future<bool> connect();
  Future<bool> writeSession(SessionLog log);
  Future<void> deleteSession(String id);
}

/// Does nothing; used in tests and where there is no health app.
class NoHealthSync implements HealthSync {
  const NoHealthSync();

  @override
  bool get supported => false;

  @override
  Future<HealthAvailability> availability() async => HealthAvailability.unavailable;

  @override
  Future<void> install() async {}

  @override
  Future<bool> connect() async => false;

  @override
  Future<bool> writeSession(SessionLog log) async => false;

  @override
  Future<void> deleteSession(String id) async {}
}

class HealthConnectSync implements HealthSync {
  HealthConnectSync();

  final _health = Health();
  bool _configured = false;

  static const _types = [HealthDataType.WORKOUT];
  static const _access = [HealthDataAccess.WRITE];

  Future<void> _configure() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  @override
  bool get supported => Platform.isAndroid;

  @override
  Future<HealthAvailability> availability() async {
    try {
      await _configure();
      return switch (await _health.getHealthConnectSdkStatus()) {
        HealthConnectSdkStatus.sdkAvailable => HealthAvailability.ready,
        HealthConnectSdkStatus.sdkUnavailableProviderUpdateRequired => HealthAvailability.needsInstall,
        _ => HealthAvailability.unavailable,
      };
    } catch (e) {
      debugPrint('Health Connect status failed: $e');
      return HealthAvailability.unavailable;
    }
  }

  @override
  Future<void> install() async {
    try {
      await _configure();
      await _health.installHealthConnect();
    } catch (e) {
      debugPrint('Health Connect install failed: $e');
    }
  }

  @override
  Future<bool> connect() async {
    try {
      await _configure();
      if (await _health.hasPermissions(_types, permissions: _access) == true) return true;
      await _health.requestAuthorization(_types, permissions: _access);
      return await _health.hasPermissions(_types, permissions: _access) == true;
    } catch (e) {
      debugPrint('Health Connect permission failed: $e');
      return false;
    }
  }

  @override
  Future<bool> writeSession(SessionLog log) async {
    // Health Connect refuses a workout without a length, which some imported
    // ones have.
    if (!log.endedAt.isAfter(log.startedAt)) return false;
    try {
      await _configure();
      return await _health.writeWorkoutData(
        activityType: HealthWorkoutActivityType.STRENGTH_TRAINING,
        start: log.startedAt,
        end: log.endedAt,
        title: log.title,
        recordingMethod: RecordingMethod.active,
        clientRecordId: log.id,
        clientRecordVersion: 1,
        startZoneOffset: log.startedAt.timeZoneOffset,
        endZoneOffset: log.endedAt.timeZoneOffset,
      );
    } catch (e) {
      debugPrint('Health Connect write failed: $e');
      return false;
    }
  }

  @override
  Future<void> deleteSession(String id) async {
    try {
      await _configure();
      await _health.deleteByClientRecordId(dataTypeKey: HealthDataType.WORKOUT, clientRecordId: id);
    } catch (e) {
      debugPrint('Health Connect delete failed: $e');
    }
  }
}
