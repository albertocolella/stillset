import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/wordmark.dart';
import '../workout/alert_permissions.dart';

/// Before the first questions: says what the notifications are for before
/// Android asks, so that the first workout starts undisturbed. Someone who
/// turns them on also gets a second page about exact alarms, on the phones
/// that ask for them apart. "Non ora" goes on, and is not asked again.
class AlertsIntroScreen extends StatefulWidget {
  const AlertsIntroScreen({super.key, required this.first, required this.permissions, required this.onDone});

  /// The permission to start from.
  final AlertPermission first;
  final AlertPermissions permissions;
  final VoidCallback onDone;

  @override
  State<AlertsIntroScreen> createState() => _AlertsIntroScreenState();
}

class _AlertsIntroScreenState extends State<AlertsIntroScreen> {
  late AlertPermission _page = widget.first;
  bool _busy = false;

  Future<void> _done() async {
    for (final p in AlertPermission.values) {
      await AlertPermissions.setAsked(p);
    }
    if (mounted) widget.onDone();
  }

  Future<void> _allow() async {
    setState(() => _busy = true);
    if (_page == AlertPermission.exactAlarms) {
      await widget.permissions.openSettings(_page);
      return _done();
    }
    final allowed = await widget.permissions.askNotifications();
    if (!allowed || await widget.permissions.missing() != AlertPermission.exactAlarms) return _done();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _page = AlertPermission.exactAlarms;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final exact = _page == AlertPermission.exactAlarms;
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
                        _Example(exact: exact),
                        const SizedBox(height: 36),
                        Text(exact ? l.alertsExactTitle : l.alertsIntroTitle, style: StillsetFonts.heading(32)),
                        const SizedBox(height: 10),
                        Text(
                          exact ? l.alertsExactBody : l.alertsIntroBody,
                          style: const TextStyle(fontSize: 16, height: 1.5, color: StillsetColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              GradientButton(
                key: const Key('alerts.allow'),
                label: exact ? l.openPhoneSettings : l.alertsIntroAllow,
                onPressed: _busy ? null : _allow,
              ),
              const SizedBox(height: 6),
              TextButton(
                key: const Key('alerts.skip'),
                onPressed: _busy ? null : _done,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(l.notNow, style: const TextStyle(fontSize: 16, color: StillsetColors.textSecondary)),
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
  const _Example({required this.exact});

  final bool exact;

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
              child: Icon(exact ? Icons.alarm_rounded : Icons.notifications_none_rounded,
                  size: 22, color: StillsetColors.textPrimary),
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
