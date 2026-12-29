import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/backup_file.dart';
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

/// "Importa da un file": pick an export of Stillset or of another app, see what
/// it holds, import it. A Stillset file replaces the data on the phone, the
/// others add to it.
class ImportScreen extends StatefulWidget {
  const ImportScreen({
    super.key,
    required this.units,
    required this.onProfileChanged,
    this.pickFile = _pickWithSystemDialog,
  });

  final UnitSystem units;

  /// Called with the profile of a Stillset file, once it is restored.
  final ValueChanged<Profile> onProfileChanged;
  final FileReader pickFile;

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

enum _Stage { start, reading, preview, error }

class _ImportScreenState extends State<ImportScreen> {
  _Stage _stage = _Stage.start;

  /// What the file holds: one of the two, by where it comes from.
  ImportPlan? _plan;
  BackupContents? _backup;

  Future<void> _choose() async {
    final state = AppScope.of(context);
    final bytes = await widget.pickFile();
    if (bytes == null || !mounted) return;
    setState(() => _stage = _Stage.reading);
    try {
      final backup = BackupFile.isBackup(bytes) ? BackupFile.decode(bytes) : null;
      final plan = backup == null ? state.planImport(parseOtherAppExport(bytes, units: widget.units)) : null;
      setState(() {
        _backup = backup;
        _plan = plan;
        _stage = _Stage.preview;
      });
    } on Object {
      setState(() => _stage = _Stage.error);
    }
  }

  Future<void> _import() async {
    final state = AppScope.of(context);
    final backup = _backup;
    if (backup != null) {
      await state.restore(backup.data, photos: backup.photos);
      final profile = backup.profile;
      if (profile != null) widget.onProfileChanged(profile);
    } else {
      await state.applyImport(_plan!);
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final done = backup != null ? context.l10n.restoreDone : context.l10n.importDone;
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(done)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final plan = _plan;
    final backup = _backup;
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
          if (_stage == _Stage.preview && backup != null) _BackupSummary(backup: backup),
        ],
      ),
      bottomNavigationBar: BottomAction(
        child: _stage == _Stage.preview && (backup != null || !plan!.isEmpty)
            ? Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GradientButton(
                    key: const Key('import.confirm'),
                    label: backup != null ? l.restoreConfirm : l.importButton,
                    onPressed: _import,
                  ),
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

/// A Stillset file: what will be replaced, said before it happens.
class _BackupSummary extends StatelessWidget {
  const _BackupSummary({required this.backup});

  final BackupContents backup;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SurfaceCard(
      key: const Key('import.backup'),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionLabel(l.importFrom('Stillset')),
          const SizedBox(height: 8),
          Text(l.restoreConfirmTitle, style: StillsetFonts.heading(18)),
          const SizedBox(height: 6),
          Text(
            l.restoreConfirmBody(backup.data.routines.length, backup.data.sessions.length),
            style: const TextStyle(fontSize: 15, height: 1.4),
          ),
        ],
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
