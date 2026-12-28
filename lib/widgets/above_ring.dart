import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../screens/player_screen.dart';
import 'workout_visuals.dart';

/// What a screen has over its ring. It keeps the ring where the workout has it.
class AboveRing extends StatelessWidget {
  const AboveRing({super.key, this.taken = 0, this.raised = 0, this.alignment = Alignment.bottomCenter, required this.child});

  /// The room already taken from the top of the screen, below the phone's bar.
  final double taken;

  /// How much higher than in the workout the ring stands: see [raisedOn].
  final double raised;

  /// Where it stands in its room, when that is more than it needs.
  final Alignment alignment;
  final Widget child;

  /// For Settimana: 0 on most phones. On a short one the ring goes up, or the
  /// button to start would be behind the tabs.
  static double raisedOn(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    // Not the padding around [context], which its own page may have used up.
    final bars = MediaQueryData.fromView(View.of(context)).padding.vertical;
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    final top = PlayerScreen.ringTop(scale);
    final ring = math.min(FillingRing.maxWidth, size.width - 40);
    // The day's card, with its button below the name when the text is large.
    final card = (scale >= 1.4 ? 100 : 72) * scale;
    const tabs = 64;
    final needed = top + ring + 10 + card + 8 + tabs;
    // The person's name, the day and the line below it stay over the ring.
    return (needed - (size.height - bars)).clamp(0.0, _spare(scale));
  }

  /// What is left over the person's name, the day and the line below it.
  static double _spare(double scale) => math.max(0.0, PlayerScreen.ringTop(scale) - (98 + 30 * scale));

  /// Whether Settimana can have [height] more over its ring.
  static bool hasRoomFor(BuildContext context, double height) =>
      _spare(MediaQuery.textScalerOf(context).scale(10) / 10) - raisedOn(context) >= height;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: PlayerScreen.ringTop(textScale) - taken - raised),
      child: Align(
        alignment: alignment,
        heightFactor: 1,
        child: Padding(padding: const EdgeInsets.fromLTRB(0, 8, 0, 6), child: child),
      ),
    );
  }
}

/// A ring as large as the workout's, that fills when it comes in and moves
/// when [progress] changes.
class FillingRing extends StatelessWidget {
  const FillingRing({super.key, required this.progress, required this.colors, this.width = maxWidth, required this.child});

  final double progress;
  final List<Color> colors;

  /// Smaller only where what lies below would go unseen.
  final double width;
  final Widget child;

  static const time = Duration(milliseconds: 700);

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: width),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : time,
            curve: Curves.easeInOut,
            builder: (context, value, child) => ProgressRing(progress: value, colors: colors, child: child!),
            child: child,
          ),
        ),
      );

  static const maxWidth = 300.0;
}
