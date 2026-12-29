import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../data/backup_file.dart';
import '../pro/pro.dart';
import 'format.dart';

/// Saves a file with the system dialog; returns false if the person
/// cancelled.
typedef SaveFile = Future<bool> Function(String name, Uint8List bytes);

Future<bool> _saveWithSystemDialog(String name, Uint8List bytes) async =>
    await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: 'application/json') != null;

/// Exporting everything to a JSON file, from Profilo and from the monthly
/// reminder. ImportScreen reads it back.
abstract final class BackupActions {
  /// Replaced in tests.
  static SaveFile save = _saveWithSystemDialog;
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
}
