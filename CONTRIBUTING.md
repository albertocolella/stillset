# Contributing to Stillset

There are no issues here. If something is wrong, fix it and send a pull
request. You don't need to be a programmer: AI can write all of it, but you
have to test it yourself, thoroughly, on a real phone: the change, and
everything around it that it could break.

**You use the app and don't want to touch the code?** Write to the email
address on Stillset's Google Play page.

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

GitHub doesn't open a pull request without a change, so put the idea in a file:
[create `ideas/your-idea.md`](https://github.com/albertocolella/stillset/new/main?filename=ideas/your-idea.md)
in the browser, and GitHub helps you open the pull request. No code, no photo.
After a yes, the code goes in the same pull request, and the file is deleted
before merging.

**Never opened a pull request?** If you know about training, health or design,
your idea may be worth more than code. Paste this into the AI you use:

```text
I have an idea for Stillset, an open source workout app, and I can't program.
Answer in my language, in plain words.
1. Read the rules of the project:
   https://raw.githubusercontent.com/albertocolella/stillset/main/CONTRIBUTING.md
   If you can't open the link, ask me to paste the text.
2. Ask me what I would change and why, one question at a time. If my idea
   breaks a rule, tell me which one.
3. Write the idea in a few lines, in English, using only what I told you, and
   show it to me in my language too.
4. Guide me step by step, in the browser, to create a free GitHub account if I
   don't have one, and to send the idea as a draft pull request, in a file in
   the ideas folder. No code.
5. Show me the contribution terms before I send it. I tick the box myself.
```

## The pull request

- One thing at a time, as small as it can be.
- Say what was wrong, what you changed and how you tried it, on which phone.
- Add a photo or a short video of the change working on that phone. Without it
  the pull request is closed. Only a change that doesn't touch the app, such as
  a typo in this file, can do without.
- If the screen changes, follow [how Stillset looks](docs/DESIGN.md).
- `flutter analyze` and `flutter test` pass. A fixed bug comes with a test
  that failed before.
- Texts are in English, Italian, Spanish, Brazilian Portuguese, German and
  French (`lib/l10n/`). Write the ones you can and say which are missing.
- A new dependency or Android permission needs a reason.
- If you used AI, say so. You answer for the code: be ready to explain it.

One person reads and approves every pull request, in their free time. An answer
can take a while.

## Licence and paid versions

By opening a pull request, drafts included, you accept the terms below, as
they are written on that day. Tick the box in the description to confirm it:
without it the pull request can't be merged.

1. **Stillset can use your contribution forever, for free, including in paid
   versions.** You remain its author and can use it elsewhere, but you can't ask
   for payment or for its removal, even if Stillset earns money.
2. **In legal terms,** your contribution is under the
   [Apache License 2.0](LICENSE), like the rest of the code. You also give
   Alberto Colella, the author of Stillset, a perpetual, worldwide,
   non-exclusive, irrevocable, royalty-free licence to use, copy, change,
   publish, distribute, sell and sublicense it under any terms, including in
   closed versions of the app, now or in the future. This licence covers any
   patent of yours that the contribution needs, and it can be passed on together
   with the project.
3. **This also holds if your pull request is closed without being merged,** or
   if its code is rewritten.
4. **Ideas are free to use.** A pull request is public, not confidential.
   Stillset may already have something similar, in public or private code, or
   may build it later on its own. A closed pull request doesn't mean that its
   idea will never be in the app, free or paid.
5. **You have the right to give it.** You wrote it, or its licence allows this.
   If your employer may own your code, you have their permission. Name any part
   that comes from someone else.

In return, the code already published here under the Apache License stays under
it: that can't be taken back.

Nothing here removes rights that the law doesn't let you give up.

If you don't want your work in a paid version, please don't send it. The
Stillset name and logo are covered by [TRADEMARK.md](TRADEMARK.md).
