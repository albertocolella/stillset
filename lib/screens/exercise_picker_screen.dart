import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/first_run_guide.dart';
import '../widgets/format.dart';

/// Search the catalog and the person's own exercises, tick one or more, and
/// add them in the order they were ticked. Pops with the chosen exercises.
class ExercisePickerScreen extends StatefulWidget {
  const ExercisePickerScreen({super.key});

  @override
  State<ExercisePickerScreen> createState() => _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends State<ExercisePickerScreen> {
  final _query = TextEditingController();
  MuscleGroup? _group;
  final _picked = <Exercise>[];

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _toggle(Exercise e) => setState(() {
        final i = _picked.indexWhere((p) => p.id == e.id);
        i >= 0 ? _picked.removeAt(i) : _picked.add(e);
      });

  Future<void> _create() async {
    final created = await showModalBottomSheet<Exercise>(
      context: context,
      isScrollControlled: true,
      backgroundColor: StillsetColors.surface,
      builder: (_) => AppScope(
        state: AppScope.of(context),
        child: _CreateExerciseSheet(initialName: _query.text.trim()),
      ),
    );
    if (created != null) setState(() => _picked.add(created));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final results = AppScope.of(context).allExercises.search(_query.text, group: _group, languageCode: Localizations.localeOf(context).languageCode);
    final query = _query.text.trim();
    final n = _picked.length;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: Text(l.addExercises, style: StillsetFonts.heading(20)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              key: const Key('picker.search'),
              controller: _query,
              autofocus: false,
              decoration: InputDecoration(
                hintText: l.searchExercise,
                prefixIcon: const Icon(Icons.search_rounded),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _chip(l.all, null),
                for (final g in MuscleGroup.values) _chip(fmt.group(g), g),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              itemCount: results.length + (query.isEmpty ? 0 : 1),
              itemBuilder: (context, i) {
                if (i == results.length) {
                  return ListTile(
                    key: const Key('picker.create'),
                    leading: const CircleAvatar(
                      backgroundColor: StillsetColors.surfaceRaised,
                      child: Icon(Icons.add_rounded, color: StillsetColors.work),
                    ),
                    title: Text(l.createNamed(query)),
                    subtitle: Text(l.createHint),
                    onTap: _create,
                  );
                }
                final e = results[i];
                final order = _picked.indexWhere((p) => p.id == e.id);
                return ListTile(
                  title: Text(e.nameFor(Localizations.localeOf(context).languageCode)),
                  subtitle: Text(
                    [fmt.exerciseSubtitle(e), if (e.custom) l.yours].where((s) => s.isNotEmpty).join(' · '),
                    style: const TextStyle(color: StillsetColors.textSecondary),
                  ),
                  trailing: order < 0
                      ? const Icon(Icons.radio_button_unchecked_rounded, color: StillsetColors.textTertiary)
                      : CircleAvatar(
                          radius: 13,
                          backgroundColor: StillsetColors.work,
                          child: Text('${order + 1}',
                              style: const TextStyle(
                                  fontSize: 13, color: StillsetColors.background, fontWeight: FontWeight.w700)),
                        ),
                  onTap: () => _toggle(e),
                );
              },
            ),
          ),
          if (n > 0)
            BottomAction(
              child: GuideHalo(
                step: GuideStep.pickExercises,
                radius: 30,
                child: GradientButton(
                  label: l.addNExercises(n),
                  onPressed: () => Navigator.of(context).pop(List<Exercise>.of(_picked)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _chip(String label, MuscleGroup? group) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: _group == group,
          showCheckmark: false,
          onSelected: (_) => setState(() => _group = group),
        ),
      );
}

class _CreateExerciseSheet extends StatefulWidget {
  const _CreateExerciseSheet({required this.initialName});

  final String initialName;

  @override
  State<_CreateExerciseSheet> createState() => _CreateExerciseSheetState();
}

class _CreateExerciseSheetState extends State<_CreateExerciseSheet> {
  late final _name = TextEditingController(text: widget.initialName);
  final _equipment = TextEditingController();
  Muscle _muscle = Muscle.quadriceps;

  @override
  void dispose() {
    _name.dispose();
    _equipment.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final equipment = _equipment.text.trim();
    final exercise = await AppScope.of(context).addCustomExercise(
      name: _name.text,
      muscle: _muscle,
      equipment: equipment.isEmpty ? null : equipment,
    );
    if (mounted) Navigator.of(context).pop(exercise);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.newExercise, style: StillsetFonts.heading(22)),
          const SizedBox(height: 16),
          SectionLabel(l.name),
          const SizedBox(height: 8),
          TextField(
            key: const Key('create.name'),
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          SectionLabel(l.mainMuscle),
          const SizedBox(height: 8),
          DropdownButtonFormField<Muscle>(
            initialValue: _muscle,
            items: [
              for (final m in [...Muscle.values]..sort((a, b) => fmt.muscle(a).compareTo(fmt.muscle(b))))
                DropdownMenuItem(value: m, child: Text(fmt.muscle(m))),
            ],
            onChanged: (m) => setState(() => _muscle = m ?? _muscle),
          ),
          const SizedBox(height: 16),
          SectionLabel(l.equipmentOptional),
          const SizedBox(height: 8),
          TextField(
            controller: _equipment,
            decoration: InputDecoration(hintText: l.equipmentHint),
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: l.createExercise,
            onPressed: _name.text.trim().isEmpty ? null : _save,
          ),
        ],
      ),
    );
  }
}
