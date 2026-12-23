# Changelog

Versions follow MAJOR.MINOR.PATCH. MAJOR changes rarely; MINOR changes with
breaking changes or important features; PATCH changes with small features
and fixes. Each release has a section here, and the release workflow copies
that section into the GitHub release notes.

## Unreleased

- Supersets: link an exercise to the next one; their sets alternate with no rest.
- Rounds: run a routine more than once ("Giri"), or add one more round from the summary.
- Set types: warm-up, to failure and drop set. Warm-ups count neither in records nor in sets; drop sets follow with no rest.
- Vibration goes through the app's own Android code with the media vibration setting, so silent mode and the alarm vibration setting don't mute it.
- With Pro, a PRO badge next to the Settimana title.
- Body weight: a card in Profile with the latest weight, its change and the last 90 days; "Registra peso" logs one weight per day and updates the profile weight. Following it over time is part of Pro; without Pro the card updates the current weight.
- The other body measurements and progress photos, announced as Pro, are no longer planned.
- Profile warns when the phone's own vibration switch is off, with a button to its settings.
- Confetti on the summary of a finished workout, a bigger burst with a "New record" card.
- A build can plug in extra features (`ProFeatures`), with rows in Profilo → Dati.
- Privacy policy and Pro screen: automatic backup in a chosen folder or on Google Drive, and encrypted copies.
- Android's backup, when it is end-to-end encrypted, carries the key of the encrypted copies to a new phone, and nothing else (Android 12 and later).
- Moving to a new phone with Android's direct transfer (Android 12 and later) brings the data and the profile along, for free. Cloud backup stays off without Pro.
- Profile and the monthly reminder say that Android's backup does not include Stillset.
- Privacy policy and first-launch texts say more exactly what the data is for and who can read the Drive copies.

## 0.9.0

First numbered version, before the Play Store release (planned as 1.0.0).

- Routines by weekday, exercise catalog in Italian and English, custom exercises.
- Workout player: ready countdown, timed and rep sets, rests, pause, time and
  weight controls, last time and personal best, estimated calories, screen lock.
- Alerts when a timed step ends while the app is in the background.
- History with heatmap and weekly recap.
- Import from GymMane, Strong, Hevy, FitNotes and CSV; JSON export and restore.
- Health Connect.
