import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'common.dart';
import 'format.dart';

/// How to do an exercise of the catalog, in a few short steps written for
/// Stillset. Each language has its own file, by exercise id; an exercise that
/// is not in it shows nothing.
class ExerciseSteps extends StatefulWidget {
  const ExerciseSteps({super.key, required this.exerciseId});

  final String exerciseId;

  static String assetFor(String languageCode) => 'assets/data/steps_$languageCode.json';

  static Future<List<String>> load(AssetBundle bundle, String languageCode, String exerciseId) async {
    try {
      final all = await bundle.loadStructuredData(
        assetFor(languageCode),
        (raw) async => (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
      return [...?(all[exerciseId] as List?)?.cast<String>()];
    } on FlutterError {
      return const []; // not written in this language yet
    }
  }

  @override
  State<ExerciseSteps> createState() => _ExerciseStepsState();
}

class _ExerciseStepsState extends State<ExerciseSteps> {
  String? _language;
  List<String> _steps = const [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (language == _language) return;
    _language = language;
    _load(language);
  }

  Future<void> _load(String language) async {
    final steps = await ExerciseSteps.load(DefaultAssetBundle.of(context), language, widget.exerciseId);
    if (mounted && language == _language) setState(() => _steps = steps);
  }

  @override
  Widget build(BuildContext context) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    const style = TextStyle(fontSize: 16, height: 1.5, color: Color(0xFFD4D4D8));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        SectionLabel(context.l10n.howTo),
        for (final (i, step) in _steps.indexed) ...[
          const SizedBox(height: 14),
          MergeSemantics(
            child: Row(
              children: [
                _StepNumber(i + 1),
                const SizedBox(width: 12),
                Expanded(child: Text(step, style: style)),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          context.l10n.noticesLine,
          style: const TextStyle(fontSize: 13, height: 1.45, color: StillsetColors.textTertiary),
        ),
      ],
    );
  }
}

/// The number of a step in a lime ring, which grows with the phone's text size.
class _StepNumber extends StatelessWidget {
  const _StepNumber(this.number);

  final int number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.textScalerOf(context).scale(28),
      height: MediaQuery.textScalerOf(context).scale(28),
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: StillsetColors.work, width: 1.5)),
      child: Text(
        '$number',
        style: const TextStyle(fontSize: 15, height: 1, fontWeight: FontWeight.w500, color: StillsetColors.textPrimary),
      ),
    );
  }
}
