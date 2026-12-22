import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart' show LicenseEntry, LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/app_state.dart';
import 'data/exercise_catalog.dart';
import 'data/health_sync.dart';
import 'data/local_store.dart';
import 'data/profile_store.dart';
import 'l10n/app_localizations.dart';
import 'models/app_language.dart';
import 'models/profile.dart';
import 'pro/pro.dart';
import 'screens/home_shell.dart';
import 'screens/info_screens.dart';
import 'screens/onboarding_screen.dart';
import 'theme/stillset_theme.dart';

void main() => runStillset();

/// Starts the app. The Play Store build passes its store-backed [pro];
/// a build from this repository alone has no Pro.
void runStillset({Pro? pro}) {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);
  runApp(StillsetApp(
    pro: pro != null && TestUnlockPro.enabled ? TestUnlockPro(pro) : pro ?? NoPro(),
    // Health Connect opens the app on its privacy policy (see MainActivity).
    showPrivacyOnly: PlatformDispatcher.instance.defaultRouteName == privacyRoute,
    profileStore: ProfileStore(SharedPreferencesAsync()),
    loadState: () async => AppState.load(
      catalog: await ExerciseCatalog.load(rootBundle),
      store: LocalStore(await getApplicationSupportDirectory()),
      health: HealthConnectSync(),
    ),
  ));
}

/// The route MainActivity starts on when Health Connect asks for the policy.
const privacyRoute = '/privacy';

/// The bundled fonts' licences, next to the packages' ones in Crediti.
Stream<LicenseEntry> _fontLicenses() async* {
  for (final (name, file) in [('Inter', 'OFL-Inter.txt'), ('Space Grotesk', 'OFL-SpaceGrotesk.txt')]) {
    yield LicenseEntryWithLineBreaks([name], await rootBundle.loadString('assets/fonts/$file'));
  }
}

class StillsetApp extends StatefulWidget {
  const StillsetApp({
    super.key,
    required this.profileStore,
    required this.loadState,
    this.showPrivacyOnly = false,
    this.pro,
  });

  final ProfileStore profileStore;

  /// Stillset Pro; null means a build without it.
  final Pro? pro;

  /// Opened from Health Connect: shows only the privacy policy.
  final bool showPrivacyOnly;

  /// Loads the catalog and the saved routines; replaced in tests.
  final Future<AppState> Function() loadState;

  @override
  State<StillsetApp> createState() => _StillsetAppState();
}

/// Loads the profile and the saved data, then shows the first-launch
/// questions until a profile exists, and the tabs after that.
class _StillsetAppState extends State<StillsetApp> {
  late final Future<(Profile?, AppState, AppLanguage)> _loading =
      (widget.profileStore.load(), widget.loadState(), widget.profileStore.loadLanguage()).wait;
  Profile? _profile;
  AppLanguage? _language;
  late final Pro _pro = widget.pro ?? NoPro();

  Future<void> _saveProfile(Profile profile) async {
    setState(() => _profile = profile);
    await widget.profileStore.save(profile);
  }

  Future<void> _saveLanguage(AppLanguage language) async {
    setState(() => _language = language);
    await widget.profileStore.saveLanguage(language);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<(Profile?, AppState, AppLanguage)>(
      future: _loading,
      builder: (context, snapshot) {
        final loaded = snapshot.connectionState == ConnectionState.done && !snapshot.hasError;
        final state = loaded ? snapshot.requireData.$2 : null;
        final profile = _profile ?? (loaded ? snapshot.requireData.$1 : null);
        final language = _language ?? (loaded ? snapshot.requireData.$3 : AppLanguage.system);
        state?.bodyWeightKg = profile?.weightKg;
        state?.profile = profile;

        final Widget home;
        if (widget.showPrivacyOnly) {
          home = const PrivacyScreen();
        } else if (snapshot.hasError) {
          home = Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('Stillset: ${snapshot.error}', textAlign: TextAlign.center),
              ),
            ),
          );
        } else if (!loaded) {
          home = const Scaffold();
        } else if (profile == null) {
          home = OnboardingScreen(onDone: _saveProfile);
        } else {
          home = HomeShell(
            profile: profile,
            onProfileChanged: _saveProfile,
            language: language,
            onLanguageChanged: _saveLanguage,
          );
        }

        return MaterialApp(
          title: 'Stillset',
          debugShowCheckedModeBanner: false,
          theme: buildStillsetTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: language.locale,
          localeResolutionCallback: (locale, _) => AppLanguage.resolve(locale),
          // Above the navigator, so every pushed screen can reach the data.
          builder: (context, child) => ProScope(
            pro: _pro,
            child: state == null ? child! : AppScope(state: state, child: child!),
          ),
          home: home,
        );
      },
    );
  }
}
