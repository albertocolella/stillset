import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/wordmark.dart';
import 'pro.dart';

/// "Stillset Pro": what it adds, the one-time price, and a quiet way to ask
/// the store again.
class ProScreen extends StatelessWidget {
  const ProScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pro = ProScope.of(context);
    final features = [
      (Icons.backup_rounded, l.proAutoBackupTitle, l.proAutoBackupHint),
      (Icons.lock_outline_rounded, l.proEncryptedTitle, l.proEncryptedHint),
      (Icons.insights_rounded, l.proStatsTitle, l.proStatsHint),
      (Icons.monitor_weight_outlined, l.proWeightTitle, l.proWeightHint),
      (Icons.palette_outlined, l.proColorsTitle, l.proColorsHint),
    ];
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Row(
            children: [
              const StillsetWordmark(size: 30, ring: false),
              const SizedBox(width: 10),
              const ProBadge(),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            pro.unlocked ? l.proThanks : l.proIntro,
            style: const TextStyle(fontSize: 15, color: StillsetColors.textSecondary, height: 1.4),
          ),
          const SizedBox(height: 24),
          for (final (icon, title, hint) in features) ...[
            SurfaceCard(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, color: StillsetColors.work),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontSize: 15)),
                        const SizedBox(height: 2),
                        Text(hint, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          Text(l.proFreeNote, style: const TextStyle(fontSize: 13, color: StillsetColors.textTertiary, height: 1.4)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (pro.unlocked)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded, color: StillsetColors.work, size: 20),
                      const SizedBox(width: 8),
                      Text(l.proActive, style: const TextStyle(fontSize: 15)),
                    ],
                  ),
                )
              else ...[
                GradientButton(
                  key: const Key('pro.buy'),
                  label: pro.price == null ? l.proBuyNoPrice : l.proBuy(pro.price!),
                  onPressed: pro.busy || pro.price == null ? null : pro.buy,
                ),
                const SizedBox(height: 6),
                Text(l.proOnce, style: const TextStyle(fontSize: 12, color: StillsetColors.textTertiary)),
                TextButton(
                  key: const Key('pro.restore'),
                  onPressed: pro.busy ? null : pro.restore,
                  child: Text(l.proRestore, style: const TextStyle(color: StillsetColors.textSecondary)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The lime "PRO" label: on the Pro screen, the Profile card and, once
/// unlocked, the Settimana title.
class ProBadge extends StatelessWidget {
  const ProBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(gradient: StillsetGradients.work, borderRadius: BorderRadius.circular(8)),
        child: Text('PRO', style: StillsetFonts.heading(16, color: StillsetColors.background)),
      );
}

/// The Profile card that opens [ProScreen]; hidden in builds without Pro.
class ProTile extends StatelessWidget {
  const ProTile({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pro = ProScope.of(context);
    return SurfaceCard(
      key: const Key('profile.pro'),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ProScreen())),
      child: Row(
        children: [
          const ProBadge(),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              pro.unlocked ? l.proActive : l.proTileHint,
              style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
        ],
      ),
    );
  }
}
