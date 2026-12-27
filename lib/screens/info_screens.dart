import 'package:material_ui/material_ui.dart';

import '../pro/pro.dart';
import '../theme/stillset_theme.dart';
import '../widgets/body_muscles.dart';
import '../widgets/format.dart';

/// The privacy policy. Also opened by Health Connect from its permission
/// screen, so it must work without a profile or data.
///
/// The published policy (docs/privacy*.md) is the one of the public app, which
/// has no Pro. A build with Pro says what its backup and its store do too.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pro = ProScope.of(context);
    final withPro = pro.available || pro.unlocked;
    return _TextPage(
      title: l.privacyTitle,
      subtitle: l.privacyUpdated,
      sections: [
        (l.privacyShortTitle, withPro ? l.proPrivacyShortBody : l.privacyShortBody),
        (l.privacyDeviceTitle, withPro ? l.proPrivacyDeviceBody : l.privacyDeviceBody),
        (l.privacyHealthTitle, l.privacyHealthBody),
        if (withPro)
          (l.proPrivacyBackupTitle, l.proPrivacyBackupBody)
        else
          (l.privacyBackupTitle, l.privacyBackupBody),
        (l.privacyImportTitle, l.privacyImportBody),
        (l.privacyNotificationsTitle, l.privacyNotificationsBody),
        (l.privacyNoTrackingTitle, withPro ? l.proPrivacyNoTrackingBody : l.privacyNoTrackingBody),
        (l.privacyDeleteTitle, withPro ? l.proPrivacyDeleteBody : l.privacyDeleteBody),
        (l.privacyContactTitle, l.privacyContactBody),
      ],
    );
  }
}

/// That the drawings and texts are general guidance, and who answers for what.
/// Published too, from docs/notices*.md.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _TextPage(
      title: l.noticesTitle,
      sections: [
        (l.noticesTrainTitle, l.noticesTrainBody),
        (l.noticesLiabilityTitle, l.noticesLiabilityBody),
      ],
    );
  }
}

/// Where the data and fonts come from, and every package's licence.
class CreditsScreen extends StatefulWidget {
  const CreditsScreen({super.key});

  @override
  State<CreditsScreen> createState() => _CreditsScreenState();
}

class _CreditsScreenState extends State<CreditsScreen> {
  /// Whether this build has the exercise drawings, which have their own terms.
  bool _drawings = false;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _look();
  }

  Future<void> _look() async {
    try {
      await DefaultAssetBundle.of(context).loadString(BodyMuscles.asset);
    } on FlutterError {
      return; // not in this build
    }
    if (mounted) setState(() => _drawings = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return _TextPage(
      title: l.creditsTitle,
      sections: [
        (l.creditsExercisesTitle, l.creditsExercisesBody),
        (l.creditsFormatTitle, l.creditsFormatBody),
        (l.creditsFontsTitle, l.creditsFontsBody),
        (l.creditsAppTitle, _drawings ? '${l.creditsAppBody}\n${l.creditsDrawings}' : l.creditsAppBody),
      ],
      footer: OutlinedButton(
        key: const Key('credits.licenses'),
        onPressed: () => showLicensePage(context: context, applicationName: 'Stillset'),
        style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        child: Text(l.openSourceLicenses),
      ),
    );
  }
}

class _TextPage extends StatelessWidget {
  const _TextPage({required this.title, this.subtitle, required this.sections, this.footer});

  final String title;
  final String? subtitle;
  final List<(String, String)> sections;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: StillsetColors.background),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            Text(title, style: StillsetFonts.heading(28)),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: const TextStyle(fontSize: 13, color: StillsetColors.textTertiary)),
            ],
            for (final (heading, body) in sections) ...[
              const SizedBox(height: 22),
              Text(heading, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(body, style: const TextStyle(fontSize: 15, height: 1.45, color: StillsetColors.textSecondary)),
            ],
            if (footer != null) ...[const SizedBox(height: 28), footer!],
          ],
        ),
      ),
    );
  }
}
