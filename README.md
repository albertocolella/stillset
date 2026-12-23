# Stillset

A minimal, offline workout app for Android (iOS later). You plan routines by
weekday, and the workout screen shows one exercise, one set and one main
button at a time. Timed sets and rests move on by themselves; rep sets move on
when you tap **Fatto**.

The app is in Italian and English.

## Status

Not on the Play Store yet; 1.0.0 will be that release. Routines, the weekly
plan, the workout player, history, Health Connect, import from other apps and
manual export already work. See the [changelog](CHANGELOG.md).

Stillset Pro, a one-time purchase, will add automatic backups, in a folder or
on Google Drive. Its code is in a separate, private module; everything in this
repository builds and runs without it.

## Development plan

1. **Base:** Flutter project, OpenSet data model, first launch, exercise catalog.
2. **Routines and week:** routine editor, exercise picker and settings, weekly
   plan with one-off changes and linked sessions.
3. **Workout engine:** ready countdown, timed and rep sets, rests with
   notifications, pause, stop, resume after the app is closed.
4. **History:** sessions, heatmap, Monday recap, "last time" values.
5. **Integrations:** Health Connect, import from GymMane, Strong, Hevy,
   FitNotes and generic CSV files.
6. **Release:** test builds, Play Store, Pro features (backup, OpenSet
   export and import, automatic backup, progress charts).
7. **Images:** Stillset's own male and female exercise animations.

## Data format

Routines are exchanged as [OpenSet](https://github.com/getdiby/openset)
workout documents (see `lib/openset/openset_codec.dart`). The schema files
in `spec/openset/` are vendored from OpenSet under the MIT licence.

## Running

```sh
flutter pub get
flutter test
flutter run
```

## Versions

The version lives in `pubspec.yaml` as `MAJOR.MINOR.PATCH`:

- **MAJOR** changes rarely (1 is the Play Store release);
- **MINOR** changes with breaking changes or important features;
- **PATCH** changes with small features and fixes.

The build number after `+` is set by CI (workflow run plus 1000), so every APK
has its own. Profile → Info shows both.

- Every merge into `main` builds a test APK, `vX.Y.Z-test.N` (`apk.yml`). It
  includes Pro, so it is published in the private Pro repository.
- To publish a release: bump `version` in `pubspec.yaml`, move the
  "Unreleased" notes in [CHANGELOG.md](CHANGELOG.md) under the new version,
  merge, then push a tag `vX.Y.Z` on main. `release.yml` checks the tag
  against `pubspec.yaml`, runs the tests and publishes the APK with the
  changelog section as notes.

## Licence

The code is licensed under the [Apache License 2.0](LICENSE). Bundled fonts
and data keep their own licences, listed in [NOTICE](NOTICE). The Stillset
name and logo are not covered by the code licence: see
[TRADEMARK.md](TRADEMARK.md).

## Languages

Italian and English. Texts live in `lib/l10n/app_it.arb` (the template) and
`lib/l10n/app_en.arb`; `flutter gen-l10n` (run by `flutter pub get`) builds
`AppLocalizations`. The app follows the phone: Italian on Italian phones,
English everywhere else. To add a language, copy `app_en.arb`, translate it
and add the locale to the resolution in `lib/main.dart`.
