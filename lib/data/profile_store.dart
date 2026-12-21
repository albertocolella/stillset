import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';

/// Keeps the profile on the device. Routines and history will live in the
/// local database; the profile is small enough for preferences.
class ProfileStore {
  ProfileStore(this._prefs);

  static const _key = 'profile.v1';

  final SharedPreferencesAsync _prefs;

  Future<Profile?> load() async {
    final raw = await _prefs.getString(_key);
    if (raw == null) return null;
    return Profile.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
  }

  Future<void> save(Profile profile) =>
      _prefs.setString(_key, jsonEncode(profile.toJson()));
}
