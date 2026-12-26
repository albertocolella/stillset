import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import 'body_muscles.dart';
import 'common.dart';
import 'exercise_drawing.dart';
import 'format.dart';

/// The muscles of an exercise: the body from the front and from behind, with
/// their names below. Without the drawings in the build, only the names.
class MuscleSection extends StatefulWidget {
  const MuscleSection({super.key, required this.exercise, required this.sex});

  final Exercise exercise;
  final Sex? sex;

  @override
  State<MuscleSection> createState() => _MuscleSectionState();
}

class _MuscleSectionState extends State<MuscleSection> {
  Map<String, Object?>? _body;
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _load();
  }

  Future<void> _load() async {
    final body = await BodyMuscles.load(DefaultAssetBundle.of(context));
    if (mounted && body != null) setState(() => _body = body);
  }

  @override
  Widget build(BuildContext context) {
    final primary = widget.exercise.primaryMuscles;
    // Some exercises of the catalog have the same muscle in both lists.
    final secondary = [
      for (final m in widget.exercise.secondaryMuscles)
        if (!primary.contains(m)) m,
    ];
    if (primary.isEmpty && secondary.isEmpty) return const SizedBox.shrink();
    final l = context.l10n;
    final body = _body?[widget.sex == Sex.female ? 'female' : 'male'] as Map<String, Object?>?;

    Widget figure(String view, String label) => Expanded(
          child: Column(
            children: [
              AspectRatio(
                aspectRatio: BodyMuscles.width / ExerciseDrawingData.canvas,
                child: CustomPaint(
                  painter: BodyPainter(
                    body![view]! as Map<String, Object?>,
                    [for (final m in primary) m.catalogName],
                    [for (final m in secondary) m.catalogName],
                    line: 3.2,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 28),
        SectionLabel(l.musclesTitle),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: StillsetColors.surface,
            border: Border.all(color: StillsetColors.border),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (body != null) ...[
                // The names below say the same to a screen reader.
                ExcludeSemantics(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [figure('front', l.bodyFront), const SizedBox(width: 12), figure('back', l.bodyBack)],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
              if (primary.isNotEmpty) _Names(l.musclesMain(primary.length), primary, opacity: 1),
              if (primary.isNotEmpty && secondary.isNotEmpty) const SizedBox(height: 14),
              if (secondary.isNotEmpty)
                _Names(l.musclesSecondary(secondary.length), secondary, opacity: ExerciseDrawingData.secondaryOpacity),
            ],
          ),
        ),
      ],
    );
  }
}

/// Names of muscles, each with the colour it has on the body.
class _Names extends StatelessWidget {
  const _Names(this.label, this.muscles, {required this.opacity});

  final String label;
  final List<Muscle> muscles;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final fmt = Fmt.of(context);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              for (final m in muscles)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: StillsetColors.work.withValues(alpha: opacity),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(fmt.muscle(m), style: const TextStyle(fontSize: 16, color: StillsetColors.textPrimary)),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
