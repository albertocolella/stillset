import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/backup_file.dart';
import '../models/profile.dart';
import '../pro/pro.dart';
import 'format.dart';

/// Saves a file with the system dialog; returns false if the person
/// cancelled.
typedef SaveFile = Future<bool> Function(String name, Uint8List bytes);

/// Picks a file with the system dialog; null if the person cancelled.
typedef PickFile = Future<Uint8List?> Function();

Future<bool> _saveWithSystemDialog(String name, Uint8List bytes) async =>
    await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: 'application/json') != null;

Future<Uint8List?> _pickWithSystemDialog() async {
  final file = await FilePicker.pickFile();
  return file?.readAsBytes();
}

/// Exporting everything to a JSON file and restoring it, from Profilo and
/// from the monthly reminder.
abstract final class BackupActions {
  /// Replaced in tests.
  static SaveFile save = _saveWithSystemDialog;
  static PickFile pick = _pickWithSystemDialog;
  static DateTime Function() clock = DateTime.now;

  /// That Android's backup leaves Stillset out and, where Pro can be bought,
  /// that it makes copies by itself.
  static String note(BuildContext context) {
    final l = context.l10n;
    final pro = ProScope.of(context);
    return pro.available && !pro.unlocked ? '${l.backupReminderBody} ${l.backupReminderPro}' : l.backupReminderBody;
  }

  static Future<void> export(BuildContext context) async {
    final l = context.l10n;
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final now = clock();
    final bytes = BackupFile.encode(state.storedData, profile: state.profile, photos: state.readPhotos(), now: now);
    try {
      if (!await save(BackupFile.fileName(now), bytes)) return;
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l.exportFailed)));
      return;
    }
    await state.markExported(now);
    messenger.showSnackBar(SnackBar(content: Text(l.exportDone)));
  }

  /// Picks a file, asks before replacing, and restores it. Returns the
  /// profile in the file, for the caller to save.
  static Future<Profile?> restore(BuildContext context) async {
    final l = context.l10n;
    final state = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final Uint8List? bytes;
    try {
      bytes = await pick();
    } catch (_) {
      return null;
    }
    if (bytes == null || !context.mounted) return null;
    final BackupContents contents;
    try {
      contents = BackupFile.decode(bytes);
    } on FormatException {
      messenger.showSnackBar(SnackBar(content: Text(l.restoreNotBackup)));
      return null;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.restoreConfirmTitle),
        content: Text(l.restoreConfirmBody(contents.data.routines.length, contents.data.sessions.length)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
          FilledButton(
            key: const Key('restore.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.restoreConfirm),
          ),
        ],
      ),
    );
    if (ok != true) return null;
    await state.restore(contents.data, photos: contents.photos);
    messenger.showSnackBar(SnackBar(content: Text(l.restoreDone)));
    return contents.profile;
  }
}
