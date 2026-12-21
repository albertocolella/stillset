import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import 'exercise_config_screen.dart';
import 'exercise_picker_screen.dart';

/// Create or change a routine: name, rests, the "Pronto" countdown and the
/// exercises in order. Nothing is saved until "Salva".
class RoutineEditorScreen extends StatefulWidget {
  const RoutineEditorScreen({super.key, this.routine, required this.units});

  /// The routine to change, or null for a new one.
  final Routine? routine;
  final UnitSystem units;

  @override
  State<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends State<RoutineEditorScreen> {
  late Routine _draft = widget.routine ??
      Routine(id: AppState.newId('routine'), name: '', exercises: const []);
  late final _name = TextEditingController(text: _draft.name);
  bool _dirty = false;

  bool get _isNew => widget.routine == null;
  bool get _canSave => _name.text.trim().isNotEmpty && _draft.exercises.isNotEmpty;

  void _change(Routine r) => setState(() {
        _draft = r;
        _dirty = true;
      });

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final routine = _draft.copyWith(name: _name.text.trim());
    await AppScope.of(context).saveRoutine(routine);
    if (mounted) Navigator.of(context).pop(routine);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminare la routine?'),
        content: Text('«${_draft.name}» sparisce anche dai giorni a cui è assegnata.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annulla')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: StillsetColors.danger),
            child: const Text('Elimina'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await AppScope.of(context).deleteRoutine(_draft.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<bool> _confirmDiscard() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Uscire senza salvare?'),
        content: const Text('Le modifiche a questa routine andranno perse.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Resta')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Esci')),
        ],
      ),
    );
    return ok == true;
  }

  Future<void> _addExercises() async {
    final picked = await Navigator.of(context).push<List<Exercise>>(
      MaterialPageRoute(builder: (_) => const ExercisePickerScreen()),
    );
    if (picked == null || picked.isEmpty) return;
    _change(_draft.copyWith(exercises: [
      ..._draft.exercises,
      for (final e in picked) RoutineExercise.fromExercise(e),
    ]));
  }

  Future<void> _configure(int index) async {
    final result = await Navigator.of(context).push<ExerciseEdit>(MaterialPageRoute(
      builder: (_) => ExerciseConfigScreen(exercise: _draft.exercises[index], units: widget.units),
    ));
    if (result == null) return;
    final list = [..._draft.exercises];
    if (result.removed) {
      list.removeAt(index);
    } else {
      list[index] = result.exercise!;
    }
    _change(_draft.copyWith(exercises: list));
  }

  void _reorder(int from, int to) {
    final list = [..._draft.exercises];
    final item = list.removeAt(from);
    list.insert(to, item);
    _change(_draft.copyWith(exercises: list));
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _draft.exercises;
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) {
          setState(() => _dirty = false);
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: StillsetColors.background,
          title: Text(_isNew ? 'Nuova routine' : 'Modifica routine', style: StillsetFonts.heading(20)),
          actions: [
            if (!_isNew)
              PopupMenuButton<String>(
                tooltip: 'Altro',
                onSelected: (_) => _delete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'delete', child: Text('Elimina routine')),
                ],
              ),
            TextButton(
              key: const Key('routine.save'),
              onPressed: _canSave ? _save : null,
              child: const Text('Salva', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
        body: ReorderableListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          buildDefaultDragHandles: false,
          onReorderItem: _reorder,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionLabel('Nome routine'),
              const SizedBox(height: 8),
              TextField(
                key: const Key('routine.name'),
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(hintText: 'Es. Gambe e core'),
                onChanged: (_) => setState(() => _dirty = true),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _SettingBlock(
                      label: 'Recupero tra esercizi',
                      child: ValueStepper(
                        value: Fmt.duration(_draft.restBetweenExercises),
                        semanticLabel: 'Recupero tra esercizi',
                        width: 56,
                        onMinus: _draft.restBetweenExercises.inSeconds <= 0
                            ? null
                            : () => _change(_draft.copyWith(
                                restBetweenExercises: _draft.restBetweenExercises - const Duration(seconds: 15))),
                        onPlus: _draft.restBetweenExercises.inMinutes >= 10
                            ? null
                            : () => _change(_draft.copyWith(
                                restBetweenExercises: _draft.restBetweenExercises + const Duration(seconds: 15))),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _SettingBlock(
                      label: 'Pronto prima di ognuno',
                      child: ValueStepper(
                        value: _draft.readyCountdown == Duration.zero ? 'No' : Fmt.duration(_draft.readyCountdown),
                        semanticLabel: 'Pronto prima di ogni esercizio',
                        width: 56,
                        onMinus: _draft.readyCountdown.inSeconds <= 0
                            ? null
                            : () => _change(_draft.copyWith(
                                readyCountdown: _draft.readyCountdown - const Duration(seconds: 1))),
                        onPlus: _draft.readyCountdown.inSeconds >= 10
                            ? null
                            : () => _change(_draft.copyWith(
                                readyCountdown: _draft.readyCountdown + const Duration(seconds: 1))),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Routine di riscaldamento'),
                value: _draft.isWarmUp,
                onChanged: (v) => _change(_draft.copyWith(isWarmUp: v, prependToEveryWorkout: v && _draft.prependToEveryWorkout)),
              ),
              if (_draft.isWarmUp)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Aggiungi in testa a ogni allenamento'),
                  subtitle: const Text('Parte prima della prima routine di ogni giorno'),
                  value: _draft.prependToEveryWorkout,
                  onChanged: (v) => _change(_draft.copyWith(prependToEveryWorkout: v)),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SectionLabel('Esercizi · ${exercises.length}'),
                  const SizedBox(width: 12),
                  if (exercises.length > 1)
                    const Expanded(
                      child: Text('trascina per riordinare',
                          textAlign: TextAlign.right,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12, color: StillsetColors.textTertiary)),
                    ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
          itemCount: exercises.length,
          itemBuilder: (context, i) {
            final e = exercises[i];
            return Padding(
              key: ValueKey('${e.exerciseId}#$i'),
              padding: const EdgeInsets.only(bottom: 10),
              child: SurfaceCard(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                onTap: () => _configure(i),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(
                            '${Fmt.sets(e, widget.units)} · ${e.kind == ExerciseKind.reps ? 'rip.' : 'tempo'}',
                            style: const TextStyle(fontSize: 13, color: StillsetColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    ReorderableDragStartListener(
                      index: i,
                      child: const Padding(
                        padding: EdgeInsets.all(8),
                        child: Icon(Icons.drag_indicator_rounded, color: StillsetColors.textTertiary),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          footer: OutlinedButton.icon(
            key: const Key('routine.addExercise'),
            onPressed: _addExercises,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: StillsetColors.border),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Aggiungi esercizio'),
          ),
        ),
      ),
    );
  }
}

class _SettingBlock extends StatelessWidget {
  const _SettingBlock({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      child: Column(
        children: [
          Text(label.toUpperCase(), textAlign: TextAlign.center, style: StillsetFonts.label()),
          const SizedBox(height: 8),
          FittedBox(child: child),
        ],
      ),
    );
  }
}
