import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/stillset_theme.dart';
import '../widgets/above_ring.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/ring_page.dart';
import '../widgets/wordmark.dart';
import '../workout/alert_permissions.dart';

/// Says what the workout's notifications are for before Android asks. Shown
/// after the first questions and, to someone who skipped it there, once more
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
    return RingPage(
      head: const Align(alignment: Alignment.centerLeft, child: StillsetWordmark(size: 22)),
      title: l.alertsIntroTitle,
      body: l.alertsIntroBody,
      ring: (context, width) => FillingRing(
        progress: 1,
        colors: StillsetColors.set.rest,
        child: Icon(Icons.notifications_rounded, size: width * .26, color: StillsetColors.rest),
      ),
      below: widget.missing.contains(AlertPermission.exactAlarms)
          ? Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                l.alertsIntroExact,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, height: 1.4, color: StillsetColors.textSecondary),
              ),
            )
          : null,
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
              child: Text(
                widget.skipLabel?.call(l) ?? l.notNow,
                style: TextStyle(fontSize: 16, color: StillsetColors.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
