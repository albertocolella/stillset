import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_language.dart';
import '../models/profile.dart';
import '../widgets/first_run_guide.dart';

/// Keeps the profile on the device, in the preferences.
///
/// A second copy goes in `profile.json` in [directory]. The preferences also
/// hold what belongs to one phone only (the Pro check, the Drive link), so
/// Android's phone-to-phone transfer takes this file and leaves them behind:
/// see data_extraction_rules.xml.
class ProfileStore {
  ProfileStore(this._prefs, {this.directory});

  static const _key = 'profile.v1';

  final SharedPreferencesAsync _prefs;
  final Future<Directory> Function()? directory;

  /// After [load]: the profile came from another phone, so what was set up
  /// there (such as Health Connect) is not set up here.
  bool get arrivedByTransfer => _arrivedByTransfer;
  bool _arrivedByTransfer = false;

  Future<Profile?> load() async {
    final raw = await _prefs.getString(_key);
    if (raw == null) return _loadTransferred();
    final profile = Profile.fromJson((jsonDecode(raw) as Map).cast<String, Object?>());
    // Profiles saved before the file existed get theirs here.
    await _saveFile(profile, onlyIfMissing: true);
    return profile;
  }

  Future<void> save(Profile profile) async {
    await _prefs.setString(_key, jsonEncode(profile.toJson()));
    await _saveFile(profile);
  }

  Future<File?> get _file async {
    final dir = await directory?.call();
    return dir == null ? null : File('${dir.path}/profile.json');
  }

  Future<Profile?> _loadTransferred() async {
    try {
      final file = await _file;
      if (file == null || !await file.exists()) return null;
      final profile = Profile.fromJson((jsonDecode(await file.readAsString()) as Map).cast<String, Object?>());
      await _prefs.setString(_key, jsonEncode(profile.toJson()));
      _arrivedByTransfer = true;
      return profile;
    } catch (e) {
      // Without a readable file the app asks its first questions again.
      debugPrint('Could not read the transferred profile: $e');
      return null;
    }
  }

  Future<void> _saveFile(Profile profile, {bool onlyIfMissing = false}) async {
    try {
      final file = await _file;
      if (file == null || (onlyIfMissing && await file.exists())) return;
      await file.parent.create(recursive: true);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(jsonEncode(profile.toJson()), flush: true);
      await tmp.rename(file.path);
    } catch (e) {
      // The preferences hold the profile; only the transfer would miss it.
      debugPrint('Could not save the profile file: $e');
    }
  }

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
