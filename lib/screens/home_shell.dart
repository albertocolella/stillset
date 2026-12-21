import 'package:material_ui/material_ui.dart';

import '../models/app_language.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/format.dart';
import 'profile_screen.dart';
import 'routines_screen.dart';
import 'week_screen.dart';

/// The four tabs: Settimana, Routine, Storico, Profilo. Storico is filled in
/// by a later development phase.
class HomeShell extends StatefulWidget {
  const HomeShell({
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
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      WeekScreen(units: widget.profile.units),
      RoutinesScreen(units: widget.profile.units),
      _Placeholder(title: context.l10n.tabHistory, message: context.l10n.historyPlaceholder),
      ProfileScreen(
        profile: widget.profile,
        onProfileChanged: widget.onProfileChanged,
        language: widget.language,
        onLanguageChanged: widget.onLanguageChanged,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.calendar_view_week_outlined), label: context.l10n.tabWeek),
          NavigationDestination(icon: const Icon(Icons.list_rounded), label: context.l10n.tabRoutines),
          NavigationDestination(icon: const Icon(Icons.bar_chart_rounded), label: context.l10n.tabHistory),
          NavigationDestination(icon: const Icon(Icons.person_outline_rounded), label: context.l10n.tabProfile),
        ],
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: StillsetFonts.heading(32)),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(fontSize: 15, height: 1.5, color: StillsetColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
