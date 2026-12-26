import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/format.dart';
import '../widgets/wordmark.dart';

/// The very first screen: says that a short tutorial is about to start, so
/// that the shade and the halo are no surprise, and lets the person skip it.
/// The questions that follow are asked either way.
class TutorialIntroScreen extends StatelessWidget {
  const TutorialIntroScreen({super.key, required this.onStart, required this.onSkip});

  final VoidCallback onStart;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    const bodyStyle = TextStyle(fontSize: 16, height: 1.5, color: StillsetColors.textSecondary);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Align(alignment: Alignment.centerLeft, child: StillsetWordmark(size: 22)),
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Example(),
                        const SizedBox(height: 36),
                        Text(l.tutorialIntroTitle, style: StillsetFonts.heading(32)),
                        const SizedBox(height: 10),
                        Text(l.tutorialIntroBody, style: bodyStyle),
                        const SizedBox(height: 10),
                        Text(l.tutorialIntroLeave, style: bodyStyle),
                      ],
                    ),
                  ),
                ),
              ),
              GradientButton(key: const Key('tutorial.start'), label: l.tutorialIntroStart, onPressed: onStart),
              const SizedBox(height: 6),
              TextButton(
                key: const Key('tutorial.skip'),
                onPressed: onSkip,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l.skip, style: const TextStyle(fontSize: 16, color: StillsetColors.textSecondary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the guide looks like: one row lit up, the others in the shade.
class _Example extends StatelessWidget {
  const _Example();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        child: Padding(
          // Room for the halo.
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              const Opacity(opacity: 0.35, child: _Row(width: 96)),
              const SizedBox(height: 14),
              const PulsingHalo(lit: true, child: _Row(width: 150)),
              const SizedBox(height: 14),
              const Opacity(opacity: 0.35, child: _Row(width: 120)),
            ],
          ),
        ),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.width});

  /// Of the bar that stands for the text.
  final double width;

  @override
  Widget build(BuildContext context) => Container(
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: StillsetColors.surfaceRaised,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: StillsetColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: width,
              height: 10,
              decoration: BoxDecoration(color: StillsetColors.textSecondary, borderRadius: BorderRadius.circular(5)),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right_rounded, color: StillsetColors.textSecondary),
          ],
        ),
      );
}
