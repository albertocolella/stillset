import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// The file that another app shared with Stillset, or opened with it; null
/// when there is none. OpenFileActivity leaves it in the cache; it is taken
/// from there only once.
Future<Uint8List?> takeIncomingFile() async {
  try {
    final file = File('${(await getTemporaryDirectory()).path}/incoming');
    if (!await file.exists()) return null;
    final bytes = await file.readAsBytes();
    await file.delete();
    return bytes;
  } on Exception {
    return null;
  }
}
