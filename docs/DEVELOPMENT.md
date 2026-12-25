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
`AppLanguage` and to Profilo, give the exercises in
`assets/data/exercises.json` a `name_<code>` (and list the code in
`Exercise`), and write `docs/privacy-<code>.md`.

## Website

The site is in `site/` and has its own [README](../site/README.md). A change to
`site/` alone publishes the site and builds no APK; its pull requests skip the
app's tests. The privacy pages come from `docs/privacy*.md`.

## Data format

Routines are exchanged as [OpenSet](https://github.com/getdiby/openset)
workout documents (see `lib/openset/openset_codec.dart`). The schema files
in `spec/openset/` are vendored from OpenSet under the MIT licence.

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
  "Unreleased" notes in [CHANGELOG.md](../CHANGELOG.md) under the new version,
  merge, then push a tag `vX.Y.Z` on main. `release.yml` checks the tag
  against `pubspec.yaml`, runs the tests and publishes the APK with the
  changelog section as notes.
- For Google Play: start `play.yml` by hand on main. It builds the signed AAB,
  with the drawings and without Pro, and publishes it in the private Pro
  repository, to upload to Play Console. It needs the secrets `STILLSET_UPLOAD_KEYSTORE` (the
  upload key's keystore in base64, alias `stillset-upload`) and
  `STILLSET_UPLOAD_KEYSTORE_PASSWORD`. Test APKs keep the test key.
