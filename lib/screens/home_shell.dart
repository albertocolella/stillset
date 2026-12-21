import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme/stillset_theme.dart';

/// The four tabs: Settimana, Routine, Storico, Profilo. Only the frame exists
/// for now; each tab is filled in by its own development phase.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.profile});

  final Profile profile;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _Placeholder(
        title: 'Oggi',
        message: 'Nessuna routine per oggi.\nCreane una dalla scheda Routine e assegnala a un giorno.',
      ),
      const _Placeholder(title: 'Routine', message: 'Qui troverai le tue routine.'),
      const _Placeholder(title: 'Storico', message: 'Qui troverai i tuoi allenamenti.'),
      _ProfileSummary(profile: widget.profile),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.calendar_view_week_outlined), label: 'Settimana'),
          NavigationDestination(icon: Icon(Icons.list_rounded), label: 'Routine'),
          NavigationDestination(icon: Icon(Icons.bar_chart_rounded), label: 'Storico'),
          NavigationDestination(icon: Icon(Icons.person_outline_rounded), label: 'Profilo'),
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

class _ProfileSummary extends StatelessWidget {
  const _ProfileSummary({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final metric = profile.units == UnitSystem.metric;
    final height = metric
        ? '${profile.heightCm.round()} cm'
        : '${Units.cmToInch(profile.heightCm).round()} in';
    final weight = metric
        ? '${_trim(profile.weightKg)} kg'
        : '${_trim(Units.kgToLb(profile.weightKg))} lb';
    final sex = profile.sex == Sex.male ? 'Uomo' : 'Donna';
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(profile.name, style: StillsetFonts.heading(28)),
          const SizedBox(height: 4),
          Text(
            '$sex · $height · $weight',
            style: const TextStyle(fontSize: 14, color: StillsetColors.textSecondary),
          ),
        ],
      ),
    );
  }

  static String _trim(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1).replaceAll('.', ',');
}
