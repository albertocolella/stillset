import 'dart:convert';
import 'dart:typed_data';

import '../models/profile.dart';
import '../openset/openset_codec.dart';
import 'local_store.dart';

/// What a backup file holds once read.
class BackupContents {
  const BackupContents({required this.data, this.profile});

  final StoredData data;
  final Profile? profile;
}

/// The file made by "Esporta i dati": everything the person built, in JSON,
/// to keep or move to another phone. The routines are also written in
/// OpenSet (https://github.com/getdiby/openset), so other apps can read them.
abstract final class BackupFile {
  static const format = 'stillset-backup';
  static const version = 1;

  static String fileName(DateTime now) =>
      'stillset-${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}.json';

  static Uint8List encode(StoredData data, {Profile? profile, required DateTime now}) {
    final json = data.toJson()
      // Health Connect is set up per phone.
      ..remove('health_connect')
      ..remove('last_export')
      ..remove('last_backup_reminder');
    return Uint8List.fromList(utf8.encode(const JsonEncoder.withIndent(' ').convert({
      'format': format,
      'version': version,
      'exported_at': now.toUtc().toIso8601String(),
      if (profile != null) 'profile': profile.toJson(),
      'data': json,
      'openset_routines': [for (final r in data.routines) OpenSetCodec.encodeRoutine(r)],
    })));
  }

  /// Throws a [FormatException] when the bytes are not a Stillset backup.
  static BackupContents decode(Uint8List bytes) {
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } catch (_) {
      throw const FormatException('Not a JSON file');
    }
    if (json is! Map || json['format'] != format) throw const FormatException('Not a Stillset backup');
    if ((json['version'] as num? ?? 0) > version) throw const FormatException('Made by a newer Stillset');
    try {
      return BackupContents(
        data: StoredData.fromJson((json['data'] as Map).cast<String, Object?>()),
        profile: json['profile'] == null ? null : Profile.fromJson((json['profile'] as Map).cast<String, Object?>()),
      );
    } catch (e) {
      throw FormatException('Broken backup: $e');
    }
  }
}
