import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import '../widgets/above_ring.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/ring_page.dart';
import '../widgets/wordmark.dart';

/// The very first screen: a greeting in the ring, what comes next and how to
/// leave it. The questions about the person are asked either way.
class TutorialIntroScreen extends StatelessWidget {
  const TutorialIntroScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return RingPage(
      head: const Align(alignment: Alignment.centerLeft, child: StillsetWordmark(size: 22)),
      title: l.tutorialIntroTitle,
      body: '${l.tutorialIntroBody} ${l.tutorialIntroLeave}',
      ring: (context, width) => FillingRing(
        progress: 1,
        colors: StillsetColors.set.work,
        child: RingText(l.onboardingTitle),
      ),
      bottom: GradientButton(key: const Key('tutorial.start'), label: l.tutorialIntroStart, onPressed: onStart),
    );
  }
}
