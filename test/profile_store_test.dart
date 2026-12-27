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

  test('the drawings follow the gender until chosen, and the choice is saved', () {
    Profile read(Profile p) => Profile.fromJson(p.toJson());
    expect(read(profile).drawings, Sex.male);
    expect(read(profile.copyWith(sex: Sex.female)).drawings, Sex.female);
    expect(read(profile.copyWith(sex: Sex.nonBinary)).drawings, Sex.male);
    final chosen = read(profile.copyWith(sex: Sex.nonBinary, drawingsChoice: Sex.female));
    expect(chosen.drawings, Sex.female);
    expect(chosen.sex, Sex.nonBinary);
    expect(profile.toJson().containsKey('drawings'), isFalse);
  });

  test('the birth date is saved as a day, and older profiles have none', () {
    final born = profile.copyWith(birthDate: const BirthDate.full(1990, 5, 7));
    expect(born.toJson()['birth_date'], '1990-05-07');
    expect(Profile.fromJson(born.toJson()), born);
    expect(profile.toJson().containsKey('birth_date'), isFalse);
    expect(Profile.fromJson(profile.toJson()).birthDate, isNull);
    expect(profile.ageOn(DateTime(2026, 5, 7)), isNull);
    expect(born.ageOn(DateTime(2026, 5, 6)), 35);
    expect(born.ageOn(DateTime(2026, 5, 7, 8)), 36);
  });

  test('a year of birth alone stays without a day', () {
    final born = profile.copyWith(birthDate: const BirthDate(1990));
    expect(born.toJson()['birth_date'], '1990');
    expect(Profile.fromJson(born.toJson()), born);
    expect(born, isNot(profile.copyWith(birthDate: const BirthDate.full(1990, 1, 1))));
    expect(born.ageOn(DateTime(2026, 1, 1)), 36);
    expect(BirthDate.fromJson('soon'), isNull);
    expect(const BirthDate.full(1992, 2, 29).inYear(1996), const BirthDate.full(1996, 2, 29));
    expect(const BirthDate.full(1992, 2, 29).inYear(1991), const BirthDate(1991), reason: 'no such day');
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

  test('Android transfers the data, the profile and the key, and backs up only the key', () {
    final rules = File('android/app/src/main/res/xml/data_extraction_rules.xml').readAsStringSync();
    final [cloud, transfer] = rules.split('<device-transfer>');
    List<String?> paths(String part) => [for (final m in RegExp('<include [^>]*path="([^"]+)"').allMatches(part)) m[1]];
    expect(paths(transfer), [
      'stillset.db', 'stillset.db-journal', 'stillset-copy.db', 'stillset.json', 'profile.json', 'exercise_photos/', 'backup_key/',
    ]);
    expect(paths(cloud), ['backup_key/']);
    // Never where Google could read it.
    expect(cloud, contains('<cloud-backup disableIfNoEncryptionCapabilities="true">'));
    // Without it Android backs up nothing, not even the key.
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:allowBackup="true"'));
    expect(manifest, contains('android:fullBackupContent="false"'));
  });
}
