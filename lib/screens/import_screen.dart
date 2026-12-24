import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../import/import_plan.dart';
import '../import/other_apps.dart';
import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';

/// Picks a file; null when the person cancels.
typedef FileReader = Future<Uint8List?> Function();

Future<Uint8List?> _pickWithSystemDialog() async {
  final file = await FilePicker.pickFile();
  return file?.readAsBytes();
}

/// "Importa da un'altra app": pick an export, see what it holds, import it.
class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key, required this.units, this.pickFile = _pickWithSystemDialog});

  final UnitSystem units;
  final FileReader pickFile;

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

enum _Stage { start, reading, preview, error }

class _ImportScreenState extends State<ImportScreen> {
  _Stage _stage = _Stage.start;
  ImportPlan? _plan;

  Future<void> _choose() async {
    final state = AppScope.of(context);
    final bytes = await widget.pickFile();
    if (bytes == null || !mounted) return;
    setState(() => _stage = _Stage.reading);
    try {
      final data = parseOtherAppExport(bytes, units: widget.units);
      final plan = state.planImport(data);
      setState(() {
        _plan = plan;
        _stage = _Stage.preview;
      });
    } on Object {
      setState(() => _stage = _Stage.error);
    }
  }

  Future<void> _import() async {
    final plan = _plan!;
    await AppScope.of(context).applyImport(plan);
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
              style: const TextStyle(fontSize: 13, height: 1.4, color: StillsetColors.textSecondary)),
          const SizedBox(height: 24),
          if (_stage == _Stage.reading)
            Row(children: [
              const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(width: 12),
              Text(l.importReading),
            ]),
          if (_stage == _Stage.error)
            Text(l.importError, key: const Key('import.error'), style: const TextStyle(color: StillsetColors.danger)),
          if (_stage == _Stage.preview && plan != null) _Summary(plan: plan),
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
          SectionLabel(l.importFrom(plan.source.label)),
          if (plan.isEmpty) line(l.importNothing, color: StillsetColors.textSecondary),
          if (plan.sessions.isNotEmpty)
            line('${l.importWorkouts(plan.sessions.length)} · '
                '${l.importRange(fmt.shortDate(plan.firstWorkout!), fmt.shortDate(plan.lastWorkout!))}'),
          if (plan.routines.isNotEmpty) line(l.importRoutines(plan.routines.length)),
          if (plan.weekdays.isNotEmpty) line(l.importWeekdays(plan.weekdays.length)),
          if (plan.newExercises.isNotEmpty) line(l.importNewExercises(plan.newExercises.length)),
          if (plan.skippedWorkouts > 0)
            line(l.importSkipped(plan.skippedWorkouts), color: StillsetColors.textSecondary),
          if (!plan.fileHasRoutines && plan.source == ImportSource.gymmane)
            line(l.importNoRoutinesGymMane, color: StillsetColors.textSecondary),
        ],
      ),
    );
  }
}
