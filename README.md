<p align="center">
  <a href="https://albertocolella.github.io/stillset/"><img src="docs/readme/banner.png" width="640" alt="Stillset, the open source Android app that guides you while you train: routines, timer and rests, at the gym or at home."></a>
</p>

<p align="center">
  <b><a href="https://albertocolella.github.io/stillset/#demo">Try the demo in your browser</a></b> ·
  <a href="https://albertocolella.github.io/stillset/">Website</a> ·
  <a href="CHANGELOG.md">Changelog</a> ·
  <a href="CONTRIBUTING.md">Contributing</a>
</p>

You train. The timer runs itself. Stillset takes you through your own routine
one exercise, one set and one button at a time. Timed sets and rests start and
end on their own; after a set of reps, you tap the check mark.

No account, no ads, no tracking. It works in airplane mode.

<p align="center">
  <img src="docs/readme/timed-set.png" width="24%" alt="A timed treadmill run, with a line drawing of the exercise and the countdown in a ring">
  <img src="docs/readme/rest.png" width="24%" alt="A rest that counts down by itself, with the next set above">
  <img src="docs/readme/rep-set.png" width="24%" alt="A set of ten barbell squats, with reps and weight to adjust and a check mark button">
  <img src="docs/readme/week.png" width="24%" alt="The week, with a routine for each day">
</p>

> **Coming soon to Google Play.** To know when it's out, choose
> **Watch → Custom → Releases** at the top of this page.

## What it does

- **Guides the workout.** Timed sets, rep sets, supersets, rounds, warm-ups and
  drop sets. Sound, vibration and a notification tell you when to move.
- **Plans your week.** A routine for each day, for every week or just this one,
  from 900+ exercises in English, Italian, Spanish, Portuguese, German and
  French, or your own.
- **Shows how it's going.** Last time and personal best while you train, a
  calendar of your workouts and a recap every Monday.
- **Lets you in and out.** Import from GymMane, Strong, Hevy, FitNotes or CSV.
  Export everything to a file, for free, whenever you like.

Stillset doesn't give you a training plan: you bring the routine, it gets you
through it.

## Your data

Nothing leaves your phone unless you choose it, and you always know where it
goes. The app goes online only to buy Pro and to back up to Google Drive, if
you connect it. Workouts reach Health Connect only if you turn it on. Read the
[privacy policy](docs/privacy.md).

## Free and Pro

Everything you need to train is free, forever. **Stillset Pro** is a
one-time purchase, no subscription, for automatic backups (in a folder or on
Google Drive), progress charts and body weight over time.

The app in this repository is open source and works without Pro. The code of
the Pro backup, of the charts and of the purchase is closed, in a separate module.

## Build it yourself

You need [Flutter](https://docs.flutter.dev/get-started/install) (stable) and
Android 8.0 or later.

```sh
flutter pub get
flutter run
```

How the project works, from tests to releases, is in
[docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).

## Contributing

Found a bug? Fix it and send a pull request: there are no issues here. For a
new feature, open a short draft first. The app stays small on purpose, so read
the principles in [CONTRIBUTING.md](CONTRIBUTING.md) before you write code.

## Licence

The code is under the [Apache License 2.0](LICENSE). Fonts and exercise data
keep their own licences, listed in [NOTICE](NOTICE). The exercise drawings, on
the website and in the pictures, are © Alberto Colella, all rights reserved. The Stillset name and logo
are not covered: see [TRADEMARK.md](TRADEMARK.md).
