# Stillset website

The public site of the Stillset app: <https://albertocolella.github.io/stillset/>.
When this folder changes on `main`, `.github/workflows/site.yml` publishes it on GitHub Pages.

- **Home:** `index.html` (English) and `it/`, `es/`, `pt/`, `de/`, `fr/` are generated.
  `en/index.html` is the old address of the English page and redirects to the main one.
  The main page sends visitors to the page in their system's language, if there is one,
  unless they picked a language on the site (kept in the browser only).
  The Italian and English texts live in `home.py`, the other languages in `lingue.txt`
  (one line per English sentence), the workout demo and the scrolling in `app.js`.
  After a change run `python3 site/home.py` (needs Node too) and commit the result.
- **Demo drawings:** the two exercises in the demo are not in this repository. When the
  site is published, the workflow reads those two, and no others, from the author's
  private repository, and `disegni.dart` turns them into `img/disegno-*`. Without them,
  as in a copy of this repository, the demo works and their box stays empty.
- **Demo beeps:** `suoni/` has the same files as the app's `assets/sounds/`.
- **Privacy and safety notice:** `privacy*/` and `notices*/` are generated from
  `docs/privacy*.md` and `docs/notices*.md`: `python3 site/build.py`, then commit.

The site loads nothing from other servers and collects no data.

## Licences

The code is under the app's [Apache License 2.0](../LICENSE), except for:

- Exercise drawings (`img/disegno-*` on the published site): drawn by Alberto Colella for Stillset,
  © Alberto Colella, all rights reserved. They are protected by copyright and are here
  only to be shown on this site: you may not copy, change or reuse them. The same goes
  for the drawings visible in the app's pictures (`img/*.jpg`, `img/anteprima*.png`).
- The Stillset name and logo: see [TRADEMARK.md](../TRADEMARK.md).
- Fonts (`fonts/`): Inter and Space Grotesk, SIL Open Font License, cut down to
  Latin characters.
