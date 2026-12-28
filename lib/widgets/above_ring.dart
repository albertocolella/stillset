import 'package:material_ui/material_ui.dart';

import '../screens/player_screen.dart';
import 'workout_visuals.dart';

/// What a screen has over its ring. It keeps the ring where the workout has it.
class AboveRing extends StatelessWidget {
  const AboveRing({super.key, required this.taken, this.alignment = Alignment.bottomCenter, required this.child});

  /// The room already taken from the top of the screen, below the phone's bar.
  final double taken;

  /// Where it stands in its room, when that is more than it needs.
  final Alignment alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: PlayerScreen.ringTop(textScale) - taken),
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
