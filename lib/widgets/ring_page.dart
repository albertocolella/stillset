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
class RingPage extends StatefulWidget {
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
    this.writing = false,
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

  /// The ring holds a field: the keyboard goes over the page, and the ring
  /// stays as large as it was, a little higher only where its middle would be
  /// covered.
  final bool writing;

  static const padding = EdgeInsets.fromLTRB(20, HomeTabs.top, 20, 0);

  /// From the middle of the ring to the one of the button inside it.
  static const buttonInRing = 90.0;

  /// Whether the ring, [width] wide, takes in the button that the keyboard
  /// covers.
  static bool hasButtonInRing(BuildContext context, double width) =>
      width >= 260 && MediaQuery.viewInsetsOf(context).bottom > 0;

  @override
  State<RingPage> createState() => _RingPageState();
}

class _RingPageState extends State<RingPage> {
  final _content = GlobalKey();
  final _ring = GlobalKey();

  /// How much the page goes up for the keyboard.
  double _raised(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final content = _content.currentContext?.findRenderObject() as RenderBox?;
    final ring = _ring.currentContext?.findRenderObject() as RenderBox?;
    if (!widget.writing || keyboard == 0 || content == null || ring == null) return 0;
    final middle = ring.localToGlobal(ring.size.center(Offset.zero), ancestor: content).dy;
    final top = MediaQuery.viewPaddingOf(context).top;
    // To the end of the field, or of the button below it, with some air.
    final needed = RingPage.hasButtonInRing(context, ring.size.width) ? RingPage.buttonInRing + 30 : 84;
    return math.max(0, top + middle + needed - (MediaQuery.sizeOf(context).height - keyboard));
  }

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
    final note = widget.note;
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
      resizeToAvoidBottomInset: !widget.writing,
      body: SafeArea(
        maintainBottomViewPadding: widget.writing,
        child: Transform.translate(
          offset: Offset(0, -_raised(context)),
          child: Column(
            key: _content,
            children: [
              Padding(padding: RingPage.padding, child: SizedBox(height: HomeTabs.height, child: widget.head)),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    const taken = HomeTabs.top + HomeTabs.height;
                    // On a short phone the ring shrinks: all stays in sight.
                    final room = box.maxHeight - (PlayerScreen.ringTop(scale) - taken) - widget.ringExtra - (widget.below == null ? 0 : 100) - _noteHeight(context, box.maxWidth - 40);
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
                                  child: Text(widget.title, textAlign: TextAlign.center, style: StillsetFonts.heading(26).copyWith(height: 1.15)),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  widget.body,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 15, height: 1.35, color: StillsetColors.textSecondary),
                                ),
                                // The white dot stands out of the ring.
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                          Center(child: SizedBox(key: _ring, width: width, child: widget.ring(context, width))),
                          if (widget.note case final note?)
                            Padding(
                              padding: const EdgeInsets.only(top: 16),
                              child: Text(
                                note,
                                textAlign: TextAlign.center,
                                style: _noteStyle(context),
                              ),
                            ),
                          ?widget.below,
                          const SizedBox(height: 12),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (widget.bottom case final bottom?) Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 56), child: bottom),
              ),
            ],
          ),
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
