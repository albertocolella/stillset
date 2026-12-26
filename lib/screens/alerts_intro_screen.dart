import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/wordmark.dart';
import '../workout/alert_permissions.dart';

/// Says what the workout's notifications are for before Android asks. Shown
/// before the first questions and, to someone who skipped it there, once more
/// on coming back to a workout left while a timer ran: the moment an alert
/// would have helped. "Attiva" asks for all that is missing, one after the
/// other: Android has no single request for notifications and exact alarms.
class AlertsIntroScreen extends StatefulWidget {
  const AlertsIntroScreen({super.key, required this.missing, required this.permissions, this.skipLabel, required this.onDone});

  /// What to ask for.
  final List<AlertPermission> missing;
  final AlertPermissions permissions;

  /// What goes on without asking is called; "Non ora" if not given.
  final String Function(AppLocalizations l)? skipLabel;
  final VoidCallback onDone;

  @override
  State<AlertsIntroScreen> createState() => _AlertsIntroScreenState();
}

class _AlertsIntroScreenState extends State<AlertsIntroScreen> {
  bool _busy = false;

  Future<void> _allow() async {
    setState(() => _busy = true);
    // Whatever the answer: a refusal is not a skip.
    await AlertPermissions.setAsked();
    // Without notifications there is nothing to deliver on time.
    final allowed =
        !widget.missing.contains(AlertPermission.notifications) || await widget.permissions.askNotifications();
    if (allowed && widget.missing.contains(AlertPermission.exactAlarms)) {
      await widget.permissions.openSettings(AlertPermission.exactAlarms);
    }
    if (mounted) widget.onDone();
  }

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
                        Text(l.alertsIntroTitle, style: StillsetFonts.heading(32)),
                        const SizedBox(height: 10),
                        Text(l.alertsIntroBody, style: bodyStyle),
                        if (widget.missing.contains(AlertPermission.exactAlarms)) ...[
                          const SizedBox(height: 10),
                          Text(l.alertsIntroExact, style: bodyStyle),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              GradientButton(
                key: const Key('alerts.allow'),
                label: l.alertsIntroAllow,
                onPressed: _busy ? null : _allow,
              ),
              const SizedBox(height: 6),
              TextButton(
                key: const Key('alerts.skip'),
                onPressed: _busy ? null : widget.onDone,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(widget.skipLabel?.call(l) ?? l.notNow, style: const TextStyle(fontSize: 16, color: StillsetColors.textSecondary)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A notification like the ones the workout sends.
class _Example extends StatelessWidget {
  const _Example();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: StillsetColors.surfaceRaised,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: StillsetColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: StillsetColors.background),
              child: const Icon(Icons.notifications_none_rounded, size: 22, color: StillsetColors.textPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Goblet squat', style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    '${l.setOfLong(2, 4)} · ${l.alertWorkBody.toLowerCase()}',
                    style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
