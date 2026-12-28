# How Stillset looks

For whoever changes a screen, people and AI alike. The colours and the fonts are
in `lib/theme/`, the shared pieces in `lib/widgets/common.dart`: use those
before you make new ones.

## Screens

- Keep them clean, not filled up. Before you add a row, a button or an icon,
  ask what the screen loses without it.
- The app helps without being noticed. Say things in few, simple words, with
  no blame and no pressure.

- The ring is the same on every screen that has it: as large, and in the same
  place (`PlayerScreen.ringTop`), but for Settimana on short phones. It fills first, then the rest comes in.
- The tabs are at the bottom, near the thumb (`HomeTabs`). A list is
  made of rows over a thin line, cards are for what stands alone.

## Colours

- The ground is dark, tinted like the colour set in use (`Ground` in
  `lib/theme/color_set.dart`), and there is only a dark theme.
- Take every colour from `StillsetColors`, never a new one written in a widget.
  The person can change the colour set, so a fixed blue would stay blue. For the
  same reason these colours are not `const`.
- `ColorSet.work` is the blend of the rings; `StillsetColors.work`, the set's
  `accent`, is the flat colour for everything else.
- Each colour has one meaning: `work` for work, progress and the main action,
  `rest` for rests and pauses, `amber` for warnings, `danger` for errors.
- **The bright gradients are for rings, progress bars and the logo.** Full
  buttons (`GradientButton`, `FilledButton`) have one that is barely there,
  from the theme: never give them another.

## Type and shapes

- Space Grotesk for titles and big numbers (`StillsetFonts.heading`), Inter for
  the rest. Set weights with `StillsetFonts.weight`: the fonts are variable,
  and `fontWeight` alone may not show.
- Corners are round, mostly 16, and 12 for small things like chips.
- Icons are Material's rounded ones (`Icons.…_rounded`) where they exist.

## For everyone

- Texts follow the phone's font size. Check each screen at 200%, and in German,
  which has the longest words: add new screens to
  `test/language_layout_test.dart`.
- Animations are short and say something. When the phone asks for fewer
  (`MediaQuery.disableAnimationsOf`), the screen must work without them.
- Buttons without a text need a label for screen readers.
