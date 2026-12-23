import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_language.dart';
import '../models/profile.dart';
import '../widgets/first_run_guide.dart';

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

  static const _languageKey = 'language.v1';

  Future<AppLanguage> loadLanguage() async {
    final raw = await _prefs.getString(_languageKey);
    return AppLanguage.values.asNameMap()[raw] ?? AppLanguage.system;
  }

  Future<void> saveLanguage(AppLanguage language) => _prefs.setString(_languageKey, language.name);

  static const _guideKey = 'guide.v1';

  /// Where the first-run guide is; null when it is over or never started.
  Future<GuideStep?> loadGuideStep() async => GuideStep.values.asNameMap()[await _prefs.getString(_guideKey)];

  Future<void> saveGuideStep(GuideStep? step) =>
      step == null ? _prefs.remove(_guideKey) : _prefs.setString(_guideKey, step.name);
}
