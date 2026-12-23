import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:stillset/data/profile_store.dart';
import 'package:stillset/models/profile.dart';

void main() {
  const profile = Profile(name: 'Alberto', sex: Sex.male, units: UnitSystem.metric, heightCm: 178, weightKg: 76);
  late Directory dir;

  void newPreferences() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
  ProfileStore open() => ProfileStore(SharedPreferencesAsync(), directory: () async => dir);

  setUp(() {
    newPreferences();
    dir = Directory.systemTemp.createTempSync('profile_store');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  test('a transferred profile.json fills in for missing preferences, once', () async {
    await open().save(profile);
    // The new phone gets the file but not the preferences.
    newPreferences();
    final arrived = open();
    expect(await arrived.load(), profile);
    expect(arrived.arrivedByTransfer, isTrue);

    final next = open();
    expect(await next.load(), profile);
    expect(next.arrivedByTransfer, isFalse);
  });

  test('a profile saved before the file existed gets one on load', () async {
    await ProfileStore(SharedPreferencesAsync()).save(profile);
    final store = open();
    expect(await store.load(), profile);
    expect(store.arrivedByTransfer, isFalse);
    expect(File('${dir.path}/profile.json').existsSync(), isTrue);
  });

  test('a broken file asks the first questions again', () async {
    File('${dir.path}/profile.json').writeAsStringSync('{');
    final store = open();
    expect(await store.load(), isNull);
    expect(store.arrivedByTransfer, isFalse);
  });

  test('Android transfers only the data and the profile, and backs up nothing to the cloud', () {
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml').readAsStringSync();
    final transfer = rules.split('<device-transfer>').last;
    expect(RegExp('path="([^"]+)"').allMatches(transfer).map((m) => m[1]), ['stillset.json', 'profile.json']);
    expect(rules.split('<device-transfer>').first, isNot(contains('<include')));
  });
}
