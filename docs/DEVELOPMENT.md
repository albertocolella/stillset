# Developing Stillset

What Stillset does is in the [README](../README.md); how to send a change is in
[CONTRIBUTING.md](../CONTRIBUTING.md).

## Running and testing

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

## Languages

English, Italian, Spanish, Brazilian Portuguese, German and French. Texts live
in `lib/l10n/app_<code>.arb` (`app_it.arb` is the template); `flutter gen-l10n`
(run by `flutter pub get`) builds `AppLocalizations`. The app follows the
phone, or English when it doesn't have the phone's language. Every new text
goes in all the files: `test/l10n_test.dart` checks it.

To add a language, copy `app_en.arb` and translate it, add the language to
`AppLanguage` and to the Profile screen, give the exercises in
`assets/data/exercises.json` a `name_<code>` (and list the code in
`Exercise`), and write `docs/privacy-<code>.md`.

## Website

The site is in `site/` and has its own [README](../site/README.md). A change to
`site/` alone publishes the site and builds no APK; its pull requests skip the
app's tests. The privacy pages come from `docs/privacy*.md`.

## Android permissions

`android/permissions.txt` lists what the finished app may ask for, libraries
included. When a pull request could change it, CI merges the release manifest
and fails on anything else. Pull requests from others are checked against the
list on `main`, so a new permission always starts from the maintainer.

## Data format

Routines are exchanged as [OpenSet](https://github.com/getdiby/openset)
workout documents (see `lib/openset/openset_codec.dart`). The schema files
in `spec/openset/` are vendored from OpenSet under the MIT licence.

On the phone the data is in an SQLite database, `stillset.db`, with a checked
copy beside it: `lib/data/database.dart` says which files there are and when
each one is used. Workouts, sets and weigh-ins have tables; routines, week and
settings are JSON inside it, in the format of the exported file.

- A new field in a routine or a setting needs nothing.
- A new field in a workout, a set or a weigh-in needs a column: raise
  `schemaVersion`, add it to the schema, and add the step that brings older
  databases up to date. `test/database_test.dart` fails without the column.

## Versions

The version lives in `pubspec.yaml` as `MAJOR.MINOR.PATCH`:

- **MAJOR** changes rarely (1 is the Play Store release);
- **MINOR** changes with breaking changes or important features;
- **PATCH** changes with small features and fixes.

The build number after `+` is set by CI (workflow run plus 2000), so every APK
has its own. Profile → Info shows both.

- Every merge into `main` builds two test APKs (`apk.yml`):
  `vX.Y.Z-test.N-base` is the public app, from this repository, plus the
  exercise drawings; `vX.Y.Z-test.N-pro` adds the author's private extra
  features, which are not in the public app. They share the signing key, the
  build number and the data on the phone, so each installs over the other. Both
  are published in a private repository.
- To publish a release (always the public app): bump `version` in `pubspec.yaml`, move the
  "Unreleased" notes in [CHANGELOG.md](../CHANGELOG.md) under the new version,
  merge, then push a tag `vX.Y.Z` on main. `release.yml` checks the tag
  against `pubspec.yaml`, runs the tests and publishes the APK with the
  changelog section as notes.
- For Google Play: start `play.yml` by hand on main. It builds the signed AAB,
  the public app with the drawings, and publishes it in a private repository,
  to upload to Play Console. The version goes up by itself, one PATCH after the
  last bundle: change `pubspec.yaml` only for a higher one, such as 0.10.0 or
  1.0.0. Before starting it, write in [play-notes.txt](play-notes.txt) what
  changed for people since the last bundle, in few words and six languages: the
  release has it ready to paste in Play Console. It needs the secrets `STILLSET_UPLOAD_KEYSTORE`
  (the upload key's keystore in base64, alias `stillset-upload`) and
  `STILLSET_UPLOAD_KEYSTORE_PASSWORD`. Test APKs keep the test key.
