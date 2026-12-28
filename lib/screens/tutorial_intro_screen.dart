import 'package:material_ui/material_ui.dart';

import '../widgets/first_turn.dart';
import '../widgets/format.dart';
import '../widgets/ring_page.dart';
import '../widgets/wordmark.dart';

/// The very first screen: what comes next, how to leave it, and a ring to go
/// around, which starts it. The questions about the person are asked either way.
class TutorialIntroScreen extends StatelessWidget {
  const TutorialIntroScreen({super.key, required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return RingPage(
      head: const Align(alignment: Alignment.centerLeft, child: StillsetWordmark(size: 22)),
      title: l.tutorialIntroTitle,
      body: '${l.tutorialIntroTurn}\n${l.tutorialIntroLeave}',
      ring: (context, width) => FirstTurn(key: const Key('tutorial.start'), label: l.tutorialIntroStart, onDone: onStart),
    );
  }
}
