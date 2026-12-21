import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/profile_store.dart';
import 'models/profile.dart';
import 'screens/home_shell.dart';
import 'screens/onboarding_screen.dart';
import 'theme/stillset_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(StillsetApp(profileStore: ProfileStore(SharedPreferencesAsync())));
}

class StillsetApp extends StatelessWidget {
  const StillsetApp({super.key, required this.profileStore});

  final ProfileStore profileStore;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stillset',
      debugShowCheckedModeBanner: false,
      theme: buildStillsetTheme(),
      home: _Root(profileStore: profileStore),
    );
  }
}

/// Shows the first-launch questions until a profile exists, then the tabs.
class _Root extends StatefulWidget {
  const _Root({required this.profileStore});

  final ProfileStore profileStore;

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  late final Future<Profile?> _loading = widget.profileStore.load();
  Profile? _profile;

  Future<void> _completeOnboarding(Profile profile) async {
    await widget.profileStore.save(profile);
    if (mounted) setState(() => _profile = profile);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Profile?>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold();
        }
        final profile = _profile ?? snapshot.data;
        if (profile == null) {
          return OnboardingScreen(onDone: _completeOnboarding);
        }
        return HomeShell(profile: profile);
      },
    );
  }
}
