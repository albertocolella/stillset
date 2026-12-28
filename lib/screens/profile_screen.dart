import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';


import '../data/app_state.dart';
import '../widgets/sides.dart';
import '../models/sides.dart';
import '../l10n/side_names.dart';
import '../data/contact.dart';
import '../models/app_language.dart';
import '../models/profile.dart';
import '../models/workout_prefs.dart';
import '../pro/pro.dart';
import '../pro/pro_features.dart';
import '../pro/pro_screen.dart';
import 'body_weight_screen.dart';
import 'edit_profile_screen.dart';
import '../theme/stillset_theme.dart';
import '../workout/alert_permissions.dart';
import '../workout/beeper.dart';
import '../widgets/backup_actions.dart';
import '../widgets/color_set_row.dart';
import '../widgets/common.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/format.dart';
import '../widgets/hold_button.dart';
import '../widgets/wordmark.dart';
import 'import_screen.dart';
import 'info_screens.dart';
import '../widgets/whole_words.dart';

/// The Profilo tab: who the person is and the app's settings. More settings
/// (backup, Health Connect) join as their features land.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.profile,
    required this.onProfileChanged,
    required this.language,
    required this.onLanguageChanged,
    this.contactAddress = Contact.officialAddress,
    this.alertPermissions = const LocalAlertPermissions(),
    this.clock = DateTime.now,
    this.onPaused,
  });

  final Profile profile;
  final ValueChanged<Profile> onProfileChanged;
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  /// Where "Scrivimi" writes to; the row is hidden when empty.
  final String contactAddress;

  final AlertPermissions alertPermissions;

  /// Fixed in tests.
  final DateTime Function() clock;

  /// "Metti in pausa" was held.
  final VoidCallback? onPaused;

  /// Nothing to pause without a weekly plan, nor during the first steps.
  bool _canPause(BuildContext context) {
    final week = AppScope.of(context).weekPlan;
    return week.pauseOn(clock()) == null &&
        !GuideScope.running(context) &&
        [for (var d = 1; d <= 7; d++) week.forWeekday(d)].any((p) => !p.isRest);
  }

  Future<void> _write(BuildContext context) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final pro = Contact.proLine(ProScope.of(context), yes: l.contactProYes, no: l.contactProNo, order: l.contactProOrder);
    final info = await PackageInfo.fromPlatform();
    final device = await Contact.device();
    final details = [l.appVersion(info.version, info.buildNumber), ?pro, if (device.isNotEmpty) device].join(' · ');
    final opened = await Contact.compose(to: contactAddress, subject: 'Stillset', body: '\n\n--\n$details');
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(l.contactNoMailApp(contactAddress))));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final metric = profile.units == UnitSystem.metric;
    final height = switch (profile.heightCm) {
      null => null,
      final cm => metric ? '${cm.round()} cm' : '${Units.cmToInch(cm).round()} in',
    };
    final weight = switch (profile.weightKg) { null => null, final kg => fmt.weight(kg, profile.units) };
    final sex = switch (profile.sex) {
      Sex.male => l.male,
      Sex.female => l.female,
      // Not repeated in the summary: the person chose not to say.
      Sex.nonBinary || null => null,
    };
    final summary = [?sex, ?height, ?weight].join(' · ');
    // The weight has its own card, with its own invitation.
    final skipped = profile.sex == null || profile.heightCm == null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      children: [
        WholeWords(l.profileTitle, style: StillsetFonts.heading(28)),
        const SizedBox(height: 20),
        InkWell(
          key: const Key('profile.edit'),
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            final edited = await EditProfileScreen.open(context, profile);
            if (edited != null) onProfileChanged(edited);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, gradient: StillsetGradients.work),
                  child: profile.name.isEmpty
                      ? Icon(Icons.person_rounded, size: 30, color: StillsetColors.background)
                      : Text(
                          profile.name.characters.first.toUpperCase(),
                          style: StillsetFonts.heading(24, color: StillsetColors.background),
                        ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.name.isEmpty ? l.addName : profile.name, style: StillsetFonts.heading(22)),
                      if (summary.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          summary,
                          style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
                        ),
                      ],
                      // Skipped on first launch, when that was possible, or a
                      // profile made before the year was asked.
                      if (skipped || profile.birthDate == null) ...[
                        const SizedBox(height: 2),
                        Text(
                          skipped ? l.completeYourData : l.addBirthYear,
                          key: Key(skipped ? 'profile.complete' : 'profile.addBirthYear'),
                          style: TextStyle(fontSize: 14, color: StillsetColors.work),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.edit_outlined, size: 20, color: StillsetColors.textSecondary, semanticLabel: l.editProfile),
              ],
            ),
          ),
        ),
        if (ProScope.of(context).available) ...[
          const SizedBox(height: 20),
          const ProTile(),
        ],
        const SizedBox(height: 20),
        WeightCard(profile: profile, onProfileChanged: onProfileChanged),
        const SizedBox(height: 28),
        SectionLabel(l.sectionWorkout),
        const SizedBox(height: 10),
        _WorkoutPrefsCard(permissions: alertPermissions),
        if (_canPause(context)) ...[
          const SizedBox(height: 10),
          HoldOrConfirm(
            key: const Key('profile.pause'),
            label: l.pauseStart,
            question: l.pauseConfirm,
            onDone: () {
              AppScope.of(context).pause(clock());
              onPaused?.call();
            },
          ),
        ],
        const SizedBox(height: 28),
        SectionLabel(l.sectionApp),
        const SizedBox(height: 10),
        ColorSetRow(
          key: const Key('profile.colors'),
          chosen: profile.colors,
          onChanged: (set) => onProfileChanged(profile.copyWith(colors: set)),
        ),
        const SizedBox(height: 10),
        _ChoiceRow<UnitSystem>(
          key: const Key('profile.units'),
          keyPrefix: 'units',
          icon: Icons.straighten_rounded,
          title: l.units,
          options: {UnitSystem.metric: l.unitsMetric, UnitSystem.imperial: l.unitsImperial},
          selected: profile.units,
          onChanged: (u) => onProfileChanged(profile.copyWith(units: u)),
        ),
        const SizedBox(height: 10),
        _ChoiceRow<Sex>(
          key: const Key('profile.drawings'),
          keyPrefix: 'drawings',
          icon: Icons.accessibility_new_rounded,
          title: l.exerciseDrawings,
          options: {Sex.male: l.male, Sex.female: l.female},
          selected: profile.drawings,
          onChanged: (body) => onProfileChanged(profile.copyWith(drawingsChoice: body)),
        ),
        const SizedBox(height: 10),
        _ChoiceRow<AppLanguage>(
          key: const Key('profile.language'),
          keyPrefix: 'language',
          icon: Icons.translate_rounded,
          title: l.language,
          options: {
            AppLanguage.system: l.languageSystem,
            AppLanguage.italian: l.languageItalian,
            AppLanguage.english: l.languageEnglish,
            AppLanguage.spanish: l.languageSpanish,
            AppLanguage.portuguese: l.languagePortuguese,
            AppLanguage.german: l.languageGerman,
            AppLanguage.french: l.languageFrench,
          },
          selected: language,
          onChanged: onLanguageChanged,
        ),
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
              Icon(Icons.download_rounded, color: StillsetColors.work),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.importTitle, style: const TextStyle(fontSize: 15)),
                    const SizedBox(height: 2),
                    Text(l.importTileHint,
                        style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
            ],
          ),
        ),
        const SizedBox(height: 10),
        for (final tile in ProFeaturesScope.maybeOf(context)?.dataTiles(context) ?? const <Widget>[]) ...[
          tile,
          const SizedBox(height: 10),
        ],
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
          key: const Key('profile.notices'),
          icon: Icons.health_and_safety_outlined,
          title: l.noticesTitle,
          hint: l.noticesTileHint,
          open: (_) => const NoticesScreen(),
        ),
        const SizedBox(height: 10),
        _LinkTile(
          key: const Key('profile.credits'),
          icon: Icons.info_outline_rounded,
          title: l.creditsTitle,
          hint: l.creditsTileHint,
          open: (_) => const CreditsScreen(),
        ),
        if (contactAddress.isNotEmpty) ...[
          const SizedBox(height: 10),
          _LinkTile(
            key: const Key('profile.contact'),
            icon: Icons.mail_outline_rounded,
            title: l.contactTitle,
            hint: l.contactHint,
            onTap: () => _write(context),
          ),
        ],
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
            child: Column(
              children: [
                const StillsetWordmark(size: 18),
                const SizedBox(height: 6),
                Text(
                  info == null ? '' : context.l10n.appVersion(info.version, info.buildNumber),
                  key: const Key('profile.version'),
                  style: TextStyle(fontSize: 12, color: StillsetColors.textTertiary),
                ),
              ],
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

/// Start delay, sounds, vibration and screen of every workout.
class _WorkoutPrefsCard extends StatelessWidget {
  const _WorkoutPrefsCard({required this.permissions});

  final AlertPermissions permissions;

  /// Plays the same beep and buzz as the workout, so the phone's settings
  /// can be checked from here.
  static final _tryBeeper = AudioBeeper();

  Future<void> _saveSides(AppState state, SidePrefs sides) =>
      state.saveWorkoutPrefs(state.workoutPrefs.copyWith(sides: sides));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = AppScope.of(context);
    final prefs = state.workoutPrefs;
    return SurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _StartDelayRow(
            value: prefs.startDelay,
            onChanged: (v) => state.saveWorkoutPrefs(prefs.copyWith(startDelay: v)),
          ),
          SideSettingRow(
            key: const Key('prefs.startSide'),
            title: l.prefStartSide,
            hint: l.prefStartSideHint,
            value: l.sideShort(prefs.sides.first, Limb.legs),
            onTap: () async {
              final side = await showSideChoice(
                context,
                title: l.prefStartSide,
                hint: l.prefStartSideHint,
                selected: prefs.sides.first,
              );
              if (side != null) await _saveSides(state, state.workoutPrefs.sides.copyWith(first: side));
            },
          ),
          SideSettingRow(
            key: const Key('prefs.trainedSides'),
            title: l.prefTrainedSides,
            hint: switch ((prefs.sides.legs.only, prefs.sides.arms.only)) {
              (null, null) => l.prefTrainedSidesHint,
              (final leg, final arm) => [
                  if (leg != null) l.sideName(leg, Limb.legs) else l.groupLegs,
                  if (arm != null) l.sideName(arm, Limb.arms) else l.groupArms,
                ].join(' · '),
            },
            value: prefs.sides.legs.only == null && prefs.sides.arms.only == null ? l.allSides : '',
            onTap: () => showTrainedSides(context, prefs.sides, (v) => _saveSides(state, v)),
          ),
          _SwitchRow(
            key: const Key('prefs.sound'),
            title: l.prefSound,
            hint: l.prefSoundHint,
            value: prefs.sound,
            onChanged: (v) => state.saveWorkoutPrefs(prefs.copyWith(sound: v)),
            onTry: () => _tryBeeper.end(),
          ),
          _SwitchRow(
            key: const Key('prefs.vibration'),
            title: l.prefVibration,
            hint: l.prefVibrationHint,
            value: prefs.vibration,
            onChanged: (v) => state.saveWorkoutPrefs(prefs.copyWith(vibration: v)),
            onTry: () => _tryBeeper.buzzLong(),
          ),
          if (prefs.vibration) const _VibrationOffNote(),
          _AlertsOffNote(permissions: permissions),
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

/// How long a workout takes to start after "Inizia", one second at a time.
class _StartDelayRow extends StatelessWidget {
  const _StartDelayRow({required this.value, required this.onChanged});

  final Duration value;
  final ValueChanged<Duration> onChanged;

  static const _step = Duration(seconds: 1);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      key: const Key('prefs.startDelay'),
      padding: const EdgeInsets.only(right: 8),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: l.whatIsIt(l.prefStartDelay),
              excludeSemantics: true,
              onTap: () => showInfo(context, title: l.prefStartDelay, text: l.prefStartDelayInfo),
              child: InkWell(
                onTap: () => showInfo(context, title: l.prefStartDelay, text: l.prefStartDelayInfo),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(child: Text(l.prefStartDelay, style: const TextStyle(fontSize: 15))),
                          const SizedBox(width: 6),
                          Icon(Icons.info_outline_rounded, size: 18, color: StillsetColors.textSecondary),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l.prefStartDelayHint,
                        style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ValueStepper(
            value: Fmt.duration(value),
            semanticLabel: l.prefStartDelay,
            width: 56,
            onMinus: value <= Duration.zero ? null : () => onChanged(value - _step),
            onPlus: value >= WorkoutPrefs.maxStartDelay ? null : () => onChanged(value + _step),
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    super.key,
    required this.title,
    required this.hint,
    required this.value,
    required this.onChanged,
    this.onTry,
  });

  /// "Prova": gives the signal once.
  final VoidCallback? onTry;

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
                  Text(hint, style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                ],
              ),
            ),
            if (onTry case final tryIt?)
              TextButton(
                key: Key('${(key as ValueKey<String>).value}.try'),
                onPressed: tryIt,
                child: Text(context.l10n.tryIt),
              ),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// Shown under "Vibrazione" while the phone's own vibration switch is off,
/// since then no app can vibrate. Checked again when the person comes back
/// from the phone's settings.
class _VibrationOffNote extends StatefulWidget {
  const _VibrationOffNote();

  @override
  State<_VibrationOffNote> createState() => _VibrationOffNoteState();
}

class _VibrationOffNoteState extends State<_VibrationOffNote> with WidgetsBindingObserver {
  bool _off = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final on = await AudioBeeper.vibrationEnabled();
    if (mounted && _off != (on == false)) setState(() => _off = on == false);
  }

  @override
  Widget build(BuildContext context) {
    if (!_off) return const SizedBox.shrink();
    final l = context.l10n;
    return _OffNote(
      key: const Key('prefs.vibration.off'),
      icon: Icons.vibration_rounded,
      text: l.phoneVibrationOff,
      buttonKey: const Key('prefs.vibration.openSettings'),
      onOpen: AudioBeeper.openVibrationSettings,
    );
  }
}

/// Shown while the phone doesn't let the workout's alerts through, or lets
/// them come late: the way back for someone who chose "Non ora".
class _AlertsOffNote extends StatefulWidget {
  const _AlertsOffNote({required this.permissions});

  final AlertPermissions permissions;

  @override
  State<_AlertsOffNote> createState() => _AlertsOffNoteState();
}

class _AlertsOffNoteState extends State<_AlertsOffNote> with WidgetsBindingObserver {
  AlertPermission? _missing;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final missing = (await widget.permissions.missing()).firstOrNull;
    if (mounted && missing != _missing) setState(() => _missing = missing);
  }

  @override
  Widget build(BuildContext context) {
    final missing = _missing;
    if (missing == null) return const SizedBox.shrink();
    final l = context.l10n;
    return _OffNote(
      key: const Key('prefs.alerts.off'),
      icon: Icons.notifications_off_outlined,
      text: missing == AlertPermission.notifications ? l.alertsOffNote : l.alertsLateNote,
      buttonKey: const Key('prefs.alerts.openSettings'),
      onOpen: () => widget.permissions.openSettings(missing),
    );
  }
}

/// Something the phone's settings turn off, with the way to them.
class _OffNote extends StatelessWidget {
  const _OffNote({super.key, required this.icon, required this.text, required this.buttonKey, required this.onOpen});

  final IconData icon;
  final String text;
  final Key buttonKey;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 8, 4),
        decoration: BoxDecoration(
          color: StillsetColors.amber.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 18, color: StillsetColors.amber),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(text, style: TextStyle(fontSize: 13, color: StillsetColors.amber)),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: buttonKey,
                onPressed: onOpen,
                child: Text(context.l10n.openPhoneSettings),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A setting with a few options, such as "Lingua": shows the current choice,
/// and tapping it opens the options.
class _ChoiceRow<T extends Enum> extends StatelessWidget {
  const _ChoiceRow({
    super.key,
    required this.keyPrefix,
    required this.icon,
    required this.title,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  final String keyPrefix;
  final IconData icon;
  final String title;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      onTap: () async {
        final chosen = await showModalBottomSheet<T>(
          context: context,
          backgroundColor: StillsetColors.surface,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (context) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                    child: Text(title, style: StillsetFonts.heading(20)),
                  ),
                  for (final e in options.entries)
                    ListTile(
                      key: Key('$keyPrefix.${e.key.name}'),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                      title: Text(e.value, style: const TextStyle(fontSize: 16)),
                      trailing: e.key == selected ? Icon(Icons.check_rounded, color: StillsetColors.work) : null,
                      onTap: () => Navigator.pop(context, e.key),
                    ),
                ],
              ),
            ),
          ),
        );
        if (chosen != null && chosen != selected) onChanged(chosen);
      },
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: StillsetColors.surfaceRaised),
            child: Icon(icon, size: 20, color: StillsetColors.textPrimary),
          ),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
          Text(options[selected]!, style: TextStyle(fontSize: 15, color: StillsetColors.textSecondary)),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({super.key, required this.icon, required this.title, required this.hint, this.open, this.onTap});

  final IconData icon;
  final String title;
  final String hint;

  /// The screen to open, unless [onTap] does something else.
  final WidgetBuilder? open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      onTap: onTap ?? () => Navigator.of(context).push(MaterialPageRoute<void>(builder: open!)),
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
                Text(hint, style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: StillsetColors.textTertiary),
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
        // Said here too, not only in the monthly reminder: most people take
        // for granted that Android backs up every app.
        if (!ProScope.of(context).unlocked)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
            child: Text(
              BackupActions.note(context),
              key: const Key('profile.backupNote'),
              style: TextStyle(fontSize: 13, height: 1.4, color: StillsetColors.textSecondary),
            ),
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
                  Text(hint, style: TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      );
}
