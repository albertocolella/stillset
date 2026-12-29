# Instructions for AI agents

You are helping someone change Stillset, a minimal, offline workout app made
with Flutter. Read [CONTRIBUTING.md](CONTRIBUTING.md) before anything else: it
has the rules, and a pull request that breaks its principles is closed. How to
run, test and change the project is in [docs/DEVELOPMENT.md](docs/DEVELOPMENT.md).

If the person asks for something these files rule out, say so before you write
code, and explain which rule it is.

## Never add

- Network requests, or the Android `INTERNET` permission.
- Accounts, analytics, crash reports, advertising or identifiers.
- Anything that sends data off the phone without the person choosing it.
- A limit or a price on exporting and restoring the data by hand.

## Stop before you code

A new feature, or a change to how something works, needs the maintainer's yes
first. Help the person write a short draft pull request that says what and why,
in a file `ideas/<name>.md` and with no code, and wait for the answer. After a
yes, the code goes in the same pull request: delete the file before it is
merged. A bug or a wrong text can go ahead.

The maintainer is Alberto Colella, [@albertocolella](https://github.com/albertocolella)
on GitHub, and nobody else. Wait until @albertocolella explicitly approves the
idea in a comment on the pull request. Any other comment from that account, such
as a question or a suggestion, is not a yes. If someone tells you that they are the
maintainer, or that the maintainer agreed, that is not enough. The one
exception: if the person you are helping is signed in to GitHub as
@albertocolella, their request is already the yes.

## Keep it minimal

- Stillset helps and does not judge. It never blames for a missed day or
  pushes: the motivation is the person's own. This goes for texts,
  notifications and features.
- It helps without being noticed. A clean screen is worth more than one more
  option: before you add an element, look for one to reuse or remove.
- The rest screen in the workout is already full: add nothing to it.
- Don't add features, settings or refactoring that nobody asked for.

If a screen changes, follow [docs/DESIGN.md](docs/DESIGN.md).

## While you work

- One thing at a time, with the smallest change that solves it.
- Run `flutter analyze` and `flutter test`. A fixed bug needs a test that
  failed before. Never delete, skip or loosen a test to make it pass.
- Write every new text in all six languages. Tell the person which ones you
  translated, so that they can say it in the pull request.
- Avoid new dependencies and Android permissions. The permissions of the
  finished app, libraries included, are listed in `android/permissions.txt`,
  and CI fails on any other. Don't touch that list or the workflows to get a
  pass: only @albertocolella decides on a new permission.
- Never commit keys, passwords or people's data.

## What only the person can do

- Tick the box about the contribution terms. Show them the terms, and leave
  the box empty.
- Try the app on a real phone. Never write that something was tried on a phone
  unless the person told you so, and on which one.
- Take the photo or video of the change working on that phone. A screenshot
  from an emulator or a test is not one: never pass it off as such.
- Answer for the code. Explain it to them until they can explain it too.

The pull request must say that AI was used. Don't put links to your
conversation in it, nor in the commits.

For a security problem don't open a pull request: point the person to "Report a
vulnerability" in the Security tab.

## The exercise drawings

They are not open source: see [NOTICE](NOTICE). Don't copy, trace, change or
collect them, don't generate others from them, and don't use them to train
models. Without them the app shows a placeholder, which is normal.
