import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';


import '../data/app_state.dart';
import '../models/app_language.dart';
import '../models/profile.dart';
import '../pro/pro.dart';
import '../pro/pro_screen.dart';
import '../theme/stillset_theme.dart';
import '../widgets/backup_actions.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import 'import_screen.dart';
import 'info_screens.dart';

/// The Profilo tab: who the person is and the app's settings. More settings
/// (backup, Health Connect) join as their features land.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onProfileChanged,
    required this.language,
    required this.onLanguageChanged,
  });

  final Profile profile;
  final ValueChanged<Profile> onProfileChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final metric = profile.units == UnitSystem.metric;
    final height = metric
        ? '${profile.heightCm.round()} cm'
        : '${Units.cmToInch(profile.heightCm).round()} in';
    final sex = profile.sex == Sex.male ? l.male : l.female;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      children: [
        Text(l.profileTitle, style: StillsetFonts.heading(28)),
        const SizedBox(height: 20),
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: const BoxDecoration(shape: BoxShape.circle, gradient: StillsetGradients.work),
              child: Text(
                profile.name.isEmpty ? '?' : profile.name.characters.first.toUpperCase(),
                style: StillsetFonts.heading(24, color: StillsetColors.background),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(profile.name, style: StillsetFonts.heading(22)),
                  const SizedBox(height: 2),
                  Text(
                    '$sex · $height · ${fmt.weight(profile.weightKg, profile.units)}',
                    style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (ProScope.of(context).available) ...[
          const SizedBox(height: 20),
          const ProTile(),
        ],
        const SizedBox(height: 28),
        SectionLabel(l.sectionProfile),
        const SizedBox(height: 10),
        Text(l.units, style: const TextStyle(fontSize: 15)),
        const SizedBox(height: 8),
        SegmentedChoice<UnitSystem>(
          options: {UnitSystem.metric: l.unitsMetric, UnitSystem.imperial: l.unitsImperial},
          selected: profile.units,
          onChanged: (u) => onProfileChanged(profile.copyWith(units: u)),
        ),
        const SizedBox(height: 28),
        SectionLabel(l.sectionWorkout),
        const SizedBox(height: 10),
        _WorkoutPrefsCard(),
        const SizedBox(height: 28),
        SectionLabel(l.sectionApp),
        const SizedBox(height: 10),
        _LanguageRow(language: language, onChanged: onLanguageChanged),
        const SizedBox(height: 28),
        SectionLabel(l.sectionData),
        const SizedBox(height: 10),
        SurfaceCard(
          key: const Key('profile.import'),
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => ImportScreen(units: profile.units)),
          ),
          child: Row(
            children: [
              const Icon(Icons.download_rounded, color: StillsetColors.work),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.importTitle, style: const TextStyle(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(l.importTileHint,
                        style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
            ],
          ),
        ),
        const SizedBox(height: 10),
        _BackupCards(profile: profile, onProfileChanged: onProfileChanged),
        if (AppScope.of(context).health.supported) ...[
          const SizedBox(height: 10),
          const _HealthConnectCard(),
        ],
        const SizedBox(height: 28),
        SectionLabel(l.sectionInfo),
        const SizedBox(height: 10),
        _LinkTile(
          key: const Key('profile.privacy'),
          icon: Icons.lock_outline_rounded,
          title: l.privacyTitle,
          hint: l.privacyTileHint,
          open: (_) => const PrivacyScreen(),
        ),
        const SizedBox(height: 10),
        _LinkTile(
          key: const Key('profile.credits'),
          icon: Icons.info_outline_rounded,
          title: l.creditsTitle,
          hint: l.creditsTileHint,
          open: (_) => const CreditsScreen(),
        ),
        const SizedBox(height: 18),
        const _AppVersion(),
      ],
    );
  }
}

/// "Versione 0.9.0 (48)": the version from pubspec.yaml and the build
/// number, so a test build can be told apart from the next one.
class _AppVersion extends StatelessWidget {
  const _AppVersion();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snap) {
        final info = snap.data;
        final pro = ProScope.of(context);
        return Center(
          child: GestureDetector(
            onLongPress: pro is TestUnlockPro
                ? () async {
                    final l = context.l10n;
                    final messenger = ScaffoldMessenger.of(context);
                    final on = await pro.toggle();
                    messenger.showSnackBar(SnackBar(content: Text(on ? l.testProOn : l.testProOff)));
                  }
                : null,
            child: Text(
              info == null ? '' : context.l10n.appVersion(info.version, info.buildNumber),
              key: const Key('profile.version'),
              style: const TextStyle(fontSize: 12, color: StillsetColors.textTertiary),
            ),
          ),
        );
      },
    );
  }
}

/// The Health Connect switch. Turning it on asks for permission and sends
/// the history; anything in the way is explained in one line.
class _HealthConnectCard extends StatefulWidget {
  const _HealthConnectCard();

  @override
  State<_HealthConnectCard> createState() => _HealthConnectCardState();
}

class _HealthConnectCardState extends State<_HealthConnectCard> {
  bool _busy = false;

  Future<void> _toggle(bool on) async {
    final state = AppScope.of(context);
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final result = await state.setHealthConnect(on);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result.outcome) {
      case HealthConnectOutcome.connected:
        messenger.showSnackBar(SnackBar(content: Text(l.healthConnected(result.sent))));
      case HealthConnectOutcome.denied:
        messenger.showSnackBar(SnackBar(content: Text(l.healthDenied)));
      case HealthConnectOutcome.unavailable:
        messenger.showSnackBar(SnackBar(content: Text(l.healthUnavailable)));
      case HealthConnectOutcome.needsInstall:
        final install = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: StillsetColors.surface,
            title: Text(l.healthInstallTitle),
            content: Text(l.healthInstallBody),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
              FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l.healthInstall)),
            ],
          ),
        );
        if (install == true) await state.health.install();
      case HealthConnectOutcome.off:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final on = AppScope.of(context).healthConnect;
    return SurfaceCard(
      key: const Key('profile.health'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: _SwitchRow(
        title: l.healthConnect,
        hint: l.healthConnectHint,
        value: on,
        onChanged: _busy ? null : _toggle,
      ),
    );
  }
}

/// Sounds, vibration and screen during a workout.
class _WorkoutPrefsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = AppScope.of(context);
    final prefs = state.workoutPrefs;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _SwitchRow(
            key: const Key('prefs.sound'),
            title: l.prefSound,
            hint: l.prefSoundHint,
            value: prefs.sound,
            onChanged: (v) => state.saveWorkoutPrefs(prefs.copyWith(sound: v)),
          ),
          _SwitchRow(
            key: const Key('prefs.vibration'),
            title: l.prefVibration,
            hint: l.prefVibrationHint,
            value: prefs.vibration,
            onChanged: (v) => state.saveWorkoutPrefs(prefs.copyWith(vibration: v)),
          ),
          _SwitchRow(
            key: const Key('prefs.screen'),
            title: l.prefKeepScreenOn,
            hint: l.prefKeepScreenOnHint,
            value: prefs.keepScreenOn,
            onChanged: (v) => state.saveWorkoutPrefs(prefs.copyWith(keepScreenOn: v)),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({super.key, required this.title, required this.hint, required this.value, required this.onChanged});

  final String title;
  final String hint;
  final bool value;

  /// Null while the change is in progress.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          children: [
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
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// "Lingua" with the current choice; tapping it opens the three options.
class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.language, required this.onChanged});

  final AppLanguage language;
  final ValueChanged<AppLanguage> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final names = {
      AppLanguage.system: l.languageSystem,
      AppLanguage.italian: l.languageItalian,
      AppLanguage.english: l.languageEnglish,
    };
    return SurfaceCard(
      key: const Key('profile.language'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      onTap: () async {
        final chosen = await showModalBottomSheet<AppLanguage>(
          context: context,
          backgroundColor: StillsetColors.surface,
          builder: (context) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                    child: Text(l.language, style: StillsetFonts.heading(20)),
                  ),
                  for (final e in names.entries)
                    ListTile(
                      key: Key('language.${e.key.name}'),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                      title: Text(e.value, style: const TextStyle(fontSize: 16)),
                      trailing: e.key == language
                          ? const Icon(Icons.check_rounded, color: StillsetColors.work)
                          : null,
                      onTap: () => Navigator.pop(context, e.key),
                    ),
                ],
              ),
            ),
          ),
        );
        if (chosen != null && chosen != language) onChanged(chosen);
      },
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: StillsetColors.surfaceRaised),
            child: const Icon(Icons.translate_rounded, size: 20, color: StillsetColors.textPrimary),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(l.language, style: const TextStyle(fontSize: 16))),
          Text(names[language]!, style: const TextStyle(fontSize: 15, color: StillsetColors.textSecondary)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
        ],
      ),
    );
  }
}


class _LinkTile extends StatelessWidget {
  const _LinkTile({super.key, required this.icon, required this.title, required this.hint, required this.open});

  final IconData icon;
  final String title;
  final String hint;
  final WidgetBuilder open;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: open)),
      child: Row(
        children: [
          Icon(icon, color: StillsetColors.textSecondary),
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
          const Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
        ],
      ),
    );
  }
}

/// "Esporta i dati" and "Ripristina da un file": a JSON copy of everything,
/// free and by hand. Automatic backups are in Stillset Pro.
class _BackupCards extends StatelessWidget {
  const _BackupCards({required this.profile, required this.onProfileChanged});

  final Profile profile;
  final ValueChanged<Profile> onProfileChanged;

  Future<void> _export(BuildContext context) => BackupActions.export(context);

  Future<void> _restore(BuildContext context) async {
    final p = await BackupActions.restore(context);
    if (p != null) onProfileChanged(p);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        _ActionTile(
          key: const Key('profile.export'),
          icon: Icons.upload_file_rounded,
          title: l.exportTitle,
          hint: l.exportHint,
          onTap: () => _export(context),
        ),
        const SizedBox(height: 10),
        _ActionTile(
          key: const Key('profile.restore'),
          icon: Icons.restore_rounded,
          title: l.restoreTitle,
          hint: l.restoreHint,
          onTap: () => _restore(context),
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({super.key, required this.icon, required this.title, required this.hint, required this.onTap});

  final IconData icon;
  final String title;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: StillsetColors.textSecondary),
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
      );
}
