import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';

/// What the config screen hands back: the changed exercise, or a removal.
class ExerciseEdit {
  const ExerciseEdit.changed(RoutineExercise this.exercise) : removed = false;
  const ExerciseEdit.removed()
      : exercise = null,
        removed = true;

  final RoutineExercise? exercise;
  final bool removed;
}

/// Sets of one exercise in a routine: reps or time, weight per set, rest
/// between sets and a note. "Fatto" hands the result back.
class ExerciseConfigScreen extends StatefulWidget {
  const ExerciseConfigScreen({super.key, required this.exercise, required this.units});

  final RoutineExercise exercise;
  final UnitSystem units;

  @override
  State<ExerciseConfigScreen> createState() => _ExerciseConfigScreenState();
}

class _ExerciseConfigScreenState extends State<ExerciseConfigScreen> {
  late RoutineExercise _e = widget.exercise;
  late final _note = TextEditingController(text: widget.exercise.note ?? '');

  /// Weight step: 2.5 kg or 5 lb, stored in kg.
  double get _weightStepKg => widget.units == UnitSystem.metric ? 2.5 : Units.lbToKg(5);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _setKind(ExerciseKind kind) {
    if (kind == _e.kind) return;
    setState(() => _e = _e.copyWith(
          kind: kind,
          sets: [
            for (final s in _e.sets)
              kind == ExerciseKind.reps
                  ? PlannedSet.reps(10, weightKg: s.weightKg)
                  : PlannedSet.timed(const Duration(seconds: 30), weightKg: s.weightKg),
          ],
          restBetweenSets: RoutineExercise.defaultRestBetweenSets(kind),
        ));
  }

  void _setAt(int i, PlannedSet s) => setState(() {
        final sets = [..._e.sets];
        sets[i] = s;
        _e = _e.copyWith(sets: sets);
      });

  void _amount(int i, int delta) {
    final s = _e.sets[i];
    if (s.reps != null) {
      _setAt(i, PlannedSet.reps((s.reps! + delta).clamp(1, 999), weightKg: s.weightKg));
    } else {
      final secs = (s.duration!.inSeconds + delta * 5).clamp(5, 3600);
      _setAt(i, PlannedSet.timed(Duration(seconds: secs), weightKg: s.weightKg));
    }
  }

  void _weight(int i, int delta) {
    final s = _e.sets[i];
    final current = s.weightKg ?? 0;
    final next = current + delta * _weightStepKg;
    // Round to the step so lb steps don't drift.
    final steps = (next / _weightStepKg).round();
    _setAt(i, s.withWeight(steps <= 0 ? null : steps * _weightStepKg));
  }

  void _done() {
    final note = _note.text.trim();
    Navigator.of(context).pop(ExerciseEdit.changed(_e.copyWith(note: () => note.isEmpty ? null : note)));
  }

  @override
  Widget build(BuildContext context) {
    final reps = _e.kind == ExerciseKind.reps;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: Text('Configura esercizio', style: StillsetFonts.heading(20)),
        actions: [
          TextButton(
            key: const Key('config.done'),
            onPressed: _done,
            child: const Text('Fatto', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(_e.name, style: StillsetFonts.heading(24)),
          const SizedBox(height: 16),
          SegmentedChoice<ExerciseKind>(
            options: const {ExerciseKind.reps: 'Ripetizioni', ExerciseKind.time: 'A tempo'},
            selected: _e.kind,
            onChanged: _setKind,
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const SizedBox(width: 28, child: SectionLabel('#')),
              Expanded(child: Center(child: SectionLabel(reps ? 'Ripetizioni' : 'Durata'))),
              Expanded(child: Center(child: SectionLabel('Peso ${Fmt.weightUnit(widget.units)}'))),
            ],
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < _e.sets.length; i++)
            Dismissible(
              // Keys change with the count, so a removed row never reappears.
              key: ValueKey('set$i-${_e.sets.length}'),
              direction: _e.sets.length > 1 ? DismissDirection.endToStart : DismissDirection.none,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 16),
                child: const Icon(Icons.delete_outline_rounded, color: StillsetColors.danger),
              ),
              onDismissed: (_) => setState(() => _e = _e.copyWith(sets: [..._e.sets]..removeAt(i))),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text('${i + 1}', style: const TextStyle(color: StillsetColors.textSecondary)),
                    ),
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          child: ValueStepper(
                            key: Key('config.amount.$i'),
                            value: reps ? '${_e.sets[i].reps}' : Fmt.duration(_e.sets[i].duration!),
                            semanticLabel: reps ? 'Ripetizioni serie ${i + 1}' : 'Durata serie ${i + 1}',
                            width: 52,
                            onMinus: () => _amount(i, -1),
                            onPlus: () => _amount(i, 1),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: FittedBox(
                          child: ValueStepper(
                            key: Key('config.weight.$i'),
                            value: _e.sets[i].weightKg == null
                                ? '—'
                                : Fmt.number(Fmt.weightValue(_e.sets[i].weightKg!, widget.units)),
                            semanticLabel: 'Peso serie ${i + 1}',
                            width: 56,
                            onMinus: _e.sets[i].weightKg == null ? null : () => _weight(i, -1),
                            onPlus: () => _weight(i, 1),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_e.sets.length > 1)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Text('Scorri una serie verso sinistra per toglierla',
                  style: TextStyle(fontSize: 12, color: StillsetColors.textTertiary)),
            ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            key: const Key('config.addSet'),
            onPressed: () => setState(() => _e = _e.copyWith(sets: [..._e.sets, _e.sets.last])),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              side: const BorderSide(color: StillsetColors.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Aggiungi serie'),
          ),
          const SizedBox(height: 20),
          SurfaceCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            child: Row(
              children: [
                const Expanded(child: Text('Recupero tra le serie', style: TextStyle(fontSize: 15))),
                ValueStepper(
                  value: Fmt.duration(_e.restBetweenSets),
                  semanticLabel: 'Recupero tra le serie',
                  width: 56,
                  onMinus: _e.restBetweenSets.inSeconds <= 0
                      ? null
                      : () => setState(() => _e = _e.copyWith(
                          restBetweenSets: _e.restBetweenSets - const Duration(seconds: 15))),
                  onPlus: _e.restBetweenSets.inMinutes >= 10
                      ? null
                      : () => setState(() => _e = _e.copyWith(
                          restBetweenSets: _e.restBetweenSets + const Duration(seconds: 15))),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const SectionLabel('Note'),
          const SizedBox(height: 8),
          TextField(
            controller: _note,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(hintText: 'Es. peso sui talloni, schiena dritta'),
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(const ExerciseEdit.removed()),
            style: TextButton.styleFrom(foregroundColor: StillsetColors.danger),
            icon: const Icon(Icons.delete_outline_rounded),
            label: const Text('Togli dalla routine'),
          ),
        ],
      ),
    );
  }
}
