/// A small CSV reader for the exports of other workout apps: quoted fields,
/// doubled quotes inside them, line breaks inside quotes, and either `,` or
/// `;` as the separator.
class CsvTable {
  CsvTable._(this.header, this.rows);

  /// Column names, trimmed and lower-cased.
  final List<String> header;
  final List<List<String>> rows;

  /// Parses [text]; the first non-empty line is the header. A leading byte
  /// order mark is ignored.
  factory CsvTable.parse(String text) {
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    final firstLine = text.split('\n').firstWhere((l) => l.trim().isNotEmpty, orElse: () => '');
    final separator = _count(firstLine, ';') > _count(firstLine, ',') ? ';' : ',';
    final records = _records(text, separator).where((r) => r.any((f) => f.trim().isNotEmpty)).toList();
    if (records.isEmpty) return CsvTable._(const [], const []);
    return CsvTable._(
      [for (final h in records.first) h.trim().toLowerCase()],
      records.skip(1).toList(),
    );
  }

  /// Index of the first column whose name is one of [names], or -1.
  int column(List<String> names) {
    for (final n in names) {
      final i = header.indexOf(n);
      if (i >= 0) return i;
    }
    return -1;
  }

  bool has(String name) => header.contains(name);

  static int _count(String s, String ch) => ch.allMatches(s).length;

  static List<List<String>> _records(String text, String separator) {
    final records = <List<String>>[];
    var record = <String>[];
    final field = StringBuffer();
    var quoted = false;
    for (var i = 0; i < text.length; i++) {
      final ch = text[i];
      if (quoted) {
        if (ch == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            field.write('"');
            i++;
          } else {
            quoted = false;
          }
        } else {
          field.write(ch);
        }
      } else if (ch == '"') {
        quoted = true;
      } else if (ch == separator) {
        record.add(field.toString());
        field.clear();
      } else if (ch == '\n' || ch == '\r') {
        if (ch == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        record.add(field.toString());
        field.clear();
        records.add(record);
        record = <String>[];
      } else {
        field.write(ch);
      }
    }
    if (field.isNotEmpty || record.isNotEmpty) {
      record.add(field.toString());
      records.add(record);
    }
    return records;
  }
}
