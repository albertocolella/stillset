import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../screens/player_screen.dart';
import '../theme/stillset_theme.dart';
import 'above_ring.dart';
import 'format.dart';
import 'home_tabs.dart';

/// A page of the first launch: what to do is over the ring, which stands
/// where the workout has it, what is good to know is under it, and the button
/// is at the bottom.
class RingPage extends StatelessWidget {
  const RingPage({
    super.key,
    required this.head,
    required this.title,
    required this.body,
    required this.ring,
    this.ringExtra = 0,
    this.note,
    this.below,
    this.bottom,
  });

  /// The row at the top.
  final Widget head;
  final String title;
  final String body;

  /// The ring, as wide as it is told, with [ringExtra] more under it.
  final Widget Function(BuildContext context, double width) ring;
  final double ringExtra;

  /// Good to know, but not needed to go on.
  final String? note;
  final Widget? below;

  /// Its room is kept also while it is empty, so that nothing moves; null
  /// where there is never a button.
  final Widget? bottom;

  static const padding = EdgeInsets.fromLTRB(20, HomeTabs.top, 20, 0);

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
        // Larger, and the words would push the ring out of sight.
        maxScaleFactor: 1.4,
        child: Builder(builder: _page),
      );

  TextStyle _noteStyle(BuildContext context) =>
      DefaultTextStyle.of(context).style.copyWith(fontSize: 14, height: 1.35, color: StillsetColors.textSecondary);

  /// With the space around it, that the ring leaves free on a short phone.
  double _noteHeight(BuildContext context, double width) {
    final note = this.note;
    if (note == null) return 0;
    final text = TextPainter(
      text: TextSpan(text: note, style: _noteStyle(context)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final height = text.height;
    text.dispose();
    return 16 + height + 12;
  }

  Widget _page(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(padding: padding, child: SizedBox(height: HomeTabs.height, child: head)),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  const taken = HomeTabs.top + HomeTabs.height;
                  // On a short phone the ring shrinks: all stays in sight.
                  final room = box.maxHeight - (PlayerScreen.ringTop(scale) - taken) - ringExtra - (below == null ? 0 : 100) - _noteHeight(context, box.maxWidth - 40);
                  final width = math.min(room.clamp(210.0, FillingRing.maxWidth), box.maxWidth - 40);
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AboveRing(
                          taken: taken,
                          child: Column(
                            children: [
                              Semantics(
                                header: true,
                                child: Text(title, textAlign: TextAlign.center, style: StillsetFonts.heading(26).copyWith(height: 1.15)),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                body,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 15, height: 1.35, color: StillsetColors.textSecondary),
                              ),
                              // The white dot stands out of the ring.
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                        Center(child: SizedBox(width: width, child: ring(context, width))),
                        if (note case final note?)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Text(
                              note,
                              textAlign: TextAlign.center,
                              style: _noteStyle(context),
                            ),
                          ),
                        ?below,
                        const SizedBox(height: 12),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (bottom != null) Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 56), child: bottom),
            ),
          ],
        ),
      ),
    );
  }
}

/// The way back and how far one is, over a step of the first launch.
class StepsHead extends StatelessWidget {
  const StepsHead({super.key, required this.step, required this.of, required this.onBack});

  /// From 0.
  final int step;
  final int of;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          IconButton(
            key: const Key('onboarding.back'),
            tooltip: context.l10n.back,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              label: context.l10n.stepOf(step + 1, of),
              child: Row(
                children: [
                  for (var i = 0; i < of; i++)
                    Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: i <= step ? StillsetColors.work : StillsetColors.surfaceRaised,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
}

/// A word or a number in the ring, with what it is under it.
class RingText extends StatelessWidget {
  const RingText(this.text, {super.key, this.unit});

  final String text;
  final String? unit;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text, style: StillsetFonts.heading(48).copyWith(height: 1.1)),
          if (unit case final unit?) Text(unit, style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
        ],
      );
}
