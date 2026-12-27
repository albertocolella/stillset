import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';

/// What can be done to an exercise during the workout, from its box.
enum ExerciseAction { addSet, sides, swap }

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
                InkWell(
                  key: Key('exerciseMenu.${item.action.name}'),
                  onTap: () => Navigator.pop(context, item.action),
                  borderRadius: BorderRadius.circular(14),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: StillsetColors.surfaceRaised, shape: BoxShape.circle),
                          child: Icon(item.icon, size: 22, color: StillsetColors.textPrimary),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title, style: StillsetFonts.weight(const TextStyle(fontSize: 16), FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(item.detail, style: TextStyle(fontSize: 14, color: StillsetColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
