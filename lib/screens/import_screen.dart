import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/backup_file.dart';
import '../import/import_plan.dart';
import '../import/other_apps.dart';
import '../models/body_weight.dart';
import '../models/exercise.dart';
import '../models/profile.dart';
import '../models/routine.dart';
import '../models/week_plan.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';

/// Picks a file; null when the person cancels.
typedef FileReader = Future<Uint8List?> Function();

Future<Uint8List?> _pickWithSystemDialog() async {
  final file = await FilePicker.pickFile();
  return file?.readAsBytes();
}

/// "Importa i dati": pick an export of Stillset or of another app, see what it
/// adds, choose what to keep where the two differ, import it.
class ImportScreen extends StatefulWidget {
  const ImportScreen({
    super.key,
    required this.units,
    this.pickFile = _pickWithSystemDialog,
    this.file,
  });

  final UnitSystem units;
  final FileReader pickFile;

  /// A file already chosen in another app.
  final Uint8List? file;

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

enum _Stage { start, reading, preview, error }

class _ImportScreenState extends State<ImportScreen> {
  _Stage _stage = _Stage.start;

  ImportPlan? _plan;

  /// The photos in a Stillset file.
  Map<String, Uint8List> _photos = const {};

  /// The conflicts settled with the file's side.
  Set<ImportConflict> _fromFile = const {};

  @override
  void initState() {
    super.initState();
    final file = widget.file;
    if (file != null) WidgetsBinding.instance.addPostFrameCallback((_) => _read(file));
  }

  Future<void> _choose() async {
    final bytes = await widget.pickFile();
    if (bytes != null) _read(bytes);
  }

  void _read(Uint8List bytes) {
    if (!mounted) return;
    final state = AppScope.of(context);
    try {
      final backup = BackupFile.isBackup(bytes) ? BackupFile.decode(bytes) : null;
      final plan = backup == null
          ? state.planImport(parseOtherAppExport(bytes, units: widget.units))
          : state.planStillsetImport(backup);
      setState(() {
        _plan = plan;
        _photos = backup?.photos ?? const {};
        _fromFile = plan.proposal;
        _stage = _Stage.preview;
      });
    } on Object {
      setState(() => _stage = _Stage.error);
    }
  }

  Future<void> _import() async {
    await AppScope.of(context).applyImport(_plan!, fromFile: _fromFile, photos: _photos);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final done = context.l10n.importDone;
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(done)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final plan = _plan;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(l.importTitle, style: StillsetFonts.heading(20))),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(l.importIntro, style: const TextStyle(fontSize: 15, height: 1.4)),
          const SizedBox(height: 10),
          Text(l.importFormats,
              style: TextStyle(fontSize: 13, height: 1.4, color: StillsetColors.textSecondary)),
          const SizedBox(height: 24),
          if (_stage == _Stage.reading)
            Row(children: [
              const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: 12),
              Text(l.importReading),
            ]),
          if (_stage == _Stage.error)
            Text(l.importError, key: const Key('import.error'), style: TextStyle(color: StillsetColors.danger)),
          if (_stage == _Stage.preview && plan != null) _Summary(plan: plan),
          if (_stage == _Stage.preview && plan != null && plan.conflicts.isNotEmpty) ...[
            const SizedBox(height: 28),
            _Conflicts(
              plan: plan,
              units: widget.units,
              fromFile: _fromFile,
              onChanged: (chosen) => setState(() => _fromFile = chosen),
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomAction(
        child: _stage == _Stage.preview && plan != null && !plan.isEmpty
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GradientButton(key: const Key('import.confirm'), label: l.importButton, onPressed: _import),
                  TextButton(onPressed: _choose, child: Text(l.chooseAnother)),
                ],
              )
            : GradientButton(
                key: const Key('import.choose'),
                label: _stage == _Stage.start ? l.chooseFile : l.chooseAnother,
                onPressed: _stage == _Stage.reading ? null : _choose,
              ),
      ),
    );
  }
}

/// What the phone and the file both have, but not the same: each with the
/// choice between the two.
class _Conflicts extends StatelessWidget {
  const _Conflicts({required this.plan, required this.units, required this.fromFile, required this.onChanged});

  final ImportPlan plan;
  final UnitSystem units;
  final Set<ImportConflict> fromFile;
  final ValueChanged<Set<ImportConflict>> onChanged;

  /// What it is, and its two sides in a few words.
  (String, String, String) _describe(BuildContext context, ImportConflict c) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    String routine(Routine r) => [
          fmt.exercises(r.exercises.length),
          l.setsCount(r.exercises.fold(0, (n, e) => n + e.sets.length)),
        ].join(', ');
    // The routines as they are named on that side.
    String day(DayPlan d, List<Routine> known) => [
          for (final id in d.routineIds) ?known.where((r) => r.id == id).firstOrNull?.name,
        ].join(' + ');
    String exercise(Exercise e) => [e.name, ...e.primaryMuscles.map(fmt.muscle)].join(', ');
    return switch ((c.mine, c.file)) {
      (final Routine a, final Routine b) => a.name == b.name
          ? (a.name, routine(a), routine(b))
          : (a.name, '${a.name}, ${routine(a)}', '${b.name}, ${routine(b)}'),
      (final DayPlan a, final DayPlan b) => () {
          final weekday = fmt.weekday(c.id as int);
          final mine = AppScope.of(context).routines;
          return (
            weekday[0].toUpperCase() + weekday.substring(1),
            day(a, mine),
            day(b, [...plan.routines, ...mine]),
          );
        }(),
      (final Exercise a, final Exercise b) => (a.name, exercise(a), exercise(b)),
      (final WeightEntry a, final WeightEntry b) =>
        (fmt.shortDate(a.day), fmt.weight(a.kg, units), fmt.weight(b.kg, units)),
      _ => (l.importProfile, '', ''),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final conflicts = plan.conflicts;
    final soft = TextStyle(fontSize: 13, height: 1.4, color: StillsetColors.textSecondary);
    Widget choice({required Key key, required bool? file, required ValueChanged<bool> onChanged}) =>
        SegmentedChoice<bool>(
          key: key,
          options: {false: l.importKeep, true: l.importTake},
          selected: file,
          onChanged: onChanged,
        );
    return Column(
      key: const Key('import.conflicts'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.importConflicts(conflicts.length), style: StillsetFonts.heading(18)),
        const SizedBox(height: 6),
        Text(l.importProposal, style: soft),
        // With a few, one tap for all of them.
        if (conflicts.length > 2) ...[
          const SizedBox(height: 16),
          Text(l.importAll, style: const TextStyle(fontSize: 15)),
          const SizedBox(height: 8),
          choice(
            key: const Key('import.all'),
            file: fromFile.isEmpty
                ? false
                : fromFile.length == conflicts.length
                    ? true
                    : null,
            onChanged: (file) => onChanged(file ? {...conflicts} : const {}),
          ),
        ],
        for (final (i, c) in conflicts.indexed) ...[
          Divider(height: 36, color: StillsetColors.border),
          ...() {
            final (title, mine, file) = _describe(context, c);
            return [
              Text(title, style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 4),
              Text(mine == file ? l.importDetails : '${l.importHere(mine)}\n${l.importInFile(file)}', style: soft),
            ];
          }(),
          const SizedBox(height: 10),
          choice(
            key: Key('import.conflict.$i'),
            file: fromFile.contains(c),
            onChanged: (file) => onChanged(file ? {...fromFile, c} : ({...fromFile}..remove(c))),
          ),
        ],
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.plan});

  final ImportPlan plan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    Widget line(String text, {Color color = StillsetColors.textPrimary}) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(text, style: TextStyle(fontSize: 15, color: color)),
        );
    return SurfaceCard(
      key: const Key('import.summary'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(l.importFrom(plan.source?.label ?? 'Stillset')),
          if (plan.isEmpty) line(l.importNothing, color: StillsetColors.textSecondary),
          if (plan.sessions.isNotEmpty)
            line('${l.importWorkouts(plan.sessions.length)} · '
                '${l.importRange(fmt.shortDate(plan.firstWorkout!), fmt.shortDate(plan.lastWorkout!))}'),
          if (plan.routines.isNotEmpty) line(l.importRoutines(plan.routines.length)),
          if (plan.weekdays.isNotEmpty) line(l.importWeekdays(plan.weekdays.length)),
          if (plan.newExercises.isNotEmpty) line(l.importNewExercises(plan.newExercises.length)),
          if (plan.weights.isNotEmpty) line(l.importWeights(plan.weights.length)),
          if (plan.skippedWorkouts > 0)
            line(l.importSkipped(plan.skippedWorkouts), color: StillsetColors.textSecondary),
          if (plan.skippedExercises > 0)
            line(l.importUnsupported(plan.skippedExercises), color: StillsetColors.textSecondary),
          if (!plan.fileHasRoutines && plan.source == ImportSource.gymmane)
            line(l.importNoRoutinesGymMane, color: StillsetColors.textSecondary),
        ],
      ),
    );
  }
}
