import 'package:material_ui/material_ui.dart';

import '../theme/stillset_theme.dart';
import 'common.dart';
import 'format.dart';

/// Writes or changes the note of an exercise. Null when it was closed without
/// saving; an empty text takes the note away.
Future<String?> showNoteSheet(BuildContext context, {String? note}) => showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: StillsetColors.surface,
      builder: (_) => _NoteSheet(note: note),
    );

class _NoteSheet extends StatefulWidget {
  const _NoteSheet({this.note});

  final String? note;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _text = TextEditingController(text: widget.note);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.yourNotes, style: StillsetFonts.heading(22)),
              const SizedBox(height: 14),
              TextField(
                key: const Key('note.text'),
                controller: _text,
                autofocus: true,
                minLines: 2,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l.notesHint),
              ),
              const SizedBox(height: 16),
              GradientButton(
                key: const Key('note.save'),
                label: l.save,
                onPressed: () => Navigator.of(context).pop(_text.text.trim()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
