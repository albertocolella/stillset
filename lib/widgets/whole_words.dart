import 'package:material_ui/material_ui.dart';

/// A text that wraps between words, never inside one: with large system text
/// it gets only as small as its longest word needs. Not for a place that asks
/// for intrinsic sizes.
class WholeWords extends StatelessWidget {
  const WholeWords(this.text, {super.key, required this.style, this.textAlign});

  final String text;
  final TextStyle style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final base = DefaultTextStyle.of(context).style.merge(style);
          var fitted = style;
          final widest = _longestWord(context, base);
          if (widest > box.maxWidth) {
            // A little less, for the rounding of the glyphs.
            final shrink = box.maxWidth / widest * .98;
            fitted = style.copyWith(
              fontSize: base.fontSize! * shrink,
              letterSpacing: (base.letterSpacing ?? 0) * shrink,
            );
          }
          return Text(text, textAlign: textAlign, style: fitted);
        },
      );

  double _longestWord(BuildContext context, TextStyle style) {
    var widest = 0.0;
    for (final word in text.split(RegExp(r'\s+'))) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    return widest;
  }
}
