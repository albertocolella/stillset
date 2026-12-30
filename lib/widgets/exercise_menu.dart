import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// What can be done to an exercise during the workout, from its box.
enum ExerciseAction { addSet, sides, swap, skipWarmUp }

/// One row of [showExerciseMenu].
class ExerciseMenuItem {
  const ExerciseMenuItem({required this.action, required this.icon, required this.title, required this.detail});

  final ExerciseAction action;
  final IconData icon;
  final String title;

  /// What it changes, in a few words.
  final String detail;
}

/// The menu of the exercise [name], from the bottom. Only what can be done
/// now goes in [items]. Null when it is closed without choosing.
Future<ExerciseAction?> showExerciseMenu(
  BuildContext context, {
  required String name,
  required List<ExerciseMenuItem> items,
}) =>
    showModalBottomSheet<ExerciseAction>(
      context: context,
      backgroundColor: StillsetColors.surface,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(name, style: StillsetFonts.heading(22)),
              const SizedBox(height: 12),
              for (final item in items)
                SheetMenuRow(
                  key: Key('exerciseMenu.${item.action.name}'),
                  icon: item.icon,
                  title: item.title,
                  detail: item.detail,
                  onTap: () => Navigator.pop(context, item.action),
                ),
            ],
          ),
        ),
      ),
    );

/// An entry of a menu from the bottom: its sign, its name and what it does.
class SheetMenuRow extends StatelessWidget {
  const SheetMenuRow({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
    this.main = false,
  });

  final IconData icon;
  final String title;
  final String detail;
  final VoidCallback onTap;

  /// The one that most people open the menu for: its sign is in the work colour.
  final bool main;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: main ? StillsetColors.work : StillsetColors.surfaceRaised,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: main ? 26 : 22, color: main ? StillsetColors.background : StillsetColors.textPrimary),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(detail, style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
