# Contributing to Stillset

There are no issues here. If something is wrong, fix it and send a pull
request. You don't need to be a programmer: use AI if it helps, as long as you
have tried the result yourself.

**You use the app and don't want to touch the code?** Write to the email
address on Stillset's Google Play page. That is also the place for anything
about Pro, whose code is not in this repository.

**You found a security problem?** Don't open a pull request. Use
"Report a vulnerability" in the Security tab, which is private.

## Principles

A pull request that breaks one of these is closed, however good the code is.

1. **Nothing leaves the phone unless the person chooses it,** and they always
   know where it goes.
2. **No Stillset account.**
3. **No tracking:** no analytics, no automatic crash reports, no identifiers.
4. **Your data is yours.** Exporting and restoring it by hand is always free.
5. **Few things, done well.** A feature belongs here if it helps to plan, do
   or review a workout. "Other apps have it" is not a reason.

## Before you write code

- **A bug or a wrong text:** go ahead.
- **A new feature, or a change to how something works:** open a *draft* pull
  request with a few lines: what you would change, and why. Write the code
  after a yes. Many good ideas will get a no, because the app has to stay
  small, and this way you don't lose a weekend.

## The pull request

- One thing at a time, as small as it can be.
- Say what was wrong, what you changed and how you tried it, on which phone.
  Add a screenshot if the screen changes.
- `flutter analyze` and `flutter test` pass. A fixed bug comes with a test
  that failed before.
- Texts are in English, Italian, Spanish, Brazilian Portuguese, German and
  French (`lib/l10n/`). Write the ones you can and say which are missing.
- A new dependency or Android permission needs a reason.
- If you used AI, say so. You answer for the code: be ready to explain it.

One person reads and approves every pull request, in their free time. An answer
can take a while.

## Licence

What you contribute is under the [Apache License 2.0](LICENSE), like the rest.
The app on Google Play is built from this code plus Stillset Pro, which is paid
and closed. If you don't want your work in it, don't send it. The Stillset name
and logo are covered by [TRADEMARK.md](TRADEMARK.md).
