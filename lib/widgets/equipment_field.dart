import 'package:material_ui/material_ui.dart';

import '../models/exercise.dart';
import '../theme/stillset_theme.dart';
import 'format.dart';

/// Equipment as tags: the chosen ones in the box, the known ones below it to
/// tap, and any other typed by hand.
class EquipmentField extends StatefulWidget {
  const EquipmentField({super.key, required this.initial, this.known = const []});

  final List<String> initial;

  /// Tags the person already typed on other exercises, offered too.
  final List<String> known;

  @override
  State<EquipmentField> createState() => EquipmentFieldState();
}

class EquipmentFieldState extends State<EquipmentField> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  final _tags = <String>[];
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    for (final t in widget.initial) {
      _put(t);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// The tags chosen, with what is still in the text box.
  List<String> get value {
    _text.text.split(',').forEach(_put);
    return List.of(_tags);
  }

  List<String> get _all => [for (final e in Equipment.values) e.catalogName, ...widget.known];

  bool _same(String a, String b) => a.trim().toLowerCase() == b.trim().toLowerCase();

  /// Adds [raw], as the known tag when it names one.
  void _put(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return;
    final fmt = Fmt.of(context);
    final tag = _all.where((t) => _same(fmt.equipment(t), text) || _same(t, text)).firstOrNull ?? text;
    if (!_tags.any((t) => _same(t, tag))) _tags.add(tag);
  }

  void _add(String raw) => setState(() {
        _put(raw);
        _text.clear();
      });

  void _onChanged(String text) {
    if (!text.contains(',')) return setState(() {});
    final parts = text.split(',');
    setState(() {
      parts.take(parts.length - 1).forEach(_put);
      _text.text = parts.last.trimLeft();
      _text.selection = TextSelection.collapsed(offset: _text.text.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final typed = _text.text.trim();
    final free = [for (final t in _all) if (!_tags.any((s) => _same(s, t))) t];
    final offered = [
      for (final t in free) if (fmt.equipment(t).toLowerCase().contains(typed.toLowerCase())) t,
    ];
    final isNew = typed.isNotEmpty &&
        ![..._all, ..._tags].any((t) => _same(fmt.equipment(t), typed) || _same(t, typed));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListenableBuilder(
          listenable: _focus,
          builder: (context, child) => Container(
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
            decoration: BoxDecoration(
              color: StillsetColors.surface,
              border: Border.all(color: _focus.hasFocus ? StillsetColors.work : StillsetColors.border),
              borderRadius: BorderRadius.circular(16),
            ),
            child: child,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_tags.isNotEmpty)
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in _tags)
                      InputChip(
                        key: Key('equipment.tag.$t'),
                        label: Text(fmt.equipment(t)),
                        labelStyle: const TextStyle(color: StillsetColors.work, fontWeight: FontWeight.w600),
                        backgroundColor: StillsetColors.work.withValues(alpha: 0.14),
                        side: BorderSide(color: StillsetColors.work.withValues(alpha: 0.4)),
                        deleteIcon: const Icon(Icons.close_rounded, size: 18),
                        deleteIconColor: StillsetColors.work,
                        deleteButtonTooltipMessage: l.removeTag(fmt.equipment(t)),
                        onDeleted: () => setState(() => _tags.remove(t)),
                      ),
                  ],
                ),
              TextField(
                key: const Key('equipment.text'),
                controller: _text,
                focusNode: _focus,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  hintText: l.equipmentTagHint,
                  filled: false,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                ),
                onChanged: _onChanged,
                // Stays in the box, ready for another tag.
                onEditingComplete: () => typed.isEmpty ? _focus.unfocus() : _add(typed),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        // Part of the field: picking a tag leaves it ready for another.
        TextFieldTapRegion(
          child: Wrap(
            spacing: 8,
            children: [
              if (isNew)
                ActionChip(
                  key: const Key('equipment.addTyped'),
                  avatar: const Icon(Icons.add_rounded, size: 18, color: StillsetColors.work),
                  label: Text(l.addTag(typed)),
                  side: const BorderSide(color: StillsetColors.work),
                  onPressed: () => _add(typed),
                ),
              for (final t in offered)
                ActionChip(
                  key: Key('equipment.offer.$t'),
                  label: Text(fmt.equipment(t)),
                  labelStyle: const TextStyle(color: Color(0xFFD4D4D8)),
                  onPressed: () => _add(t),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
