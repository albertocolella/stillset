import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/profile_fields.dart';

/// Changes the answers of the first launch: name, gender, date of birth and
/// height. The weight and the units have their own places in Profilo. Pops
/// the [Profile] to save.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final Profile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  bool get _metric => widget.profile.units == UnitSystem.metric;

  late final _name = TextEditingController(text: widget.profile.name);
  late final String _heightBefore = () {
    final shown = _metric ? widget.profile.heightCm : Units.cmToInch(widget.profile.heightCm);
    final text = shown.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }();
  late final _height = TextEditingController(text: _heightBefore);
  final _heightFocus = FocusNode();
  late Sex _sex = widget.profile.sex;
  late DateTime? _birthDate = widget.profile.birthDate;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _height]) {
      c.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _heightFocus.dispose();
    super.dispose();
  }

  /// The profile as edited, or null while the name or the height is missing.
  Profile? get _edited {
    final name = _name.text.trim();
    final height = double.tryParse(_height.text.trim().replaceAll(',', '.'));
    if (name.isEmpty || height == null || height <= 0) return null;
    return widget.profile.copyWith(
      name: name,
      sex: _sex,
      birthDate: _birthDate,
      // Left alone, the height keeps its decimals.
      heightCm: _height.text == _heightBefore ? null : (_metric ? height : Units.inchToCm(height)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final edited = _edited;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: StillsetColors.background,
        title: FittedBox(fit: BoxFit.scaleDown, child: Text(l.editProfile, style: StillsetFonts.heading(20))),
        actions: [
          TextButton(
            key: const Key('editProfile.save'),
            onPressed: edited == null ? null : () => Navigator.of(context).pop(edited),
            child: Text(l.save, style: const TextStyle(fontSize: 16)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          SectionLabel(l.name),
          const SizedBox(height: 8),
          TextField(
            key: const Key('editProfile.name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            // The height is the only other field to type in.
            textInputAction: TextInputAction.next,
            onEditingComplete: _heightFocus.requestFocus,
            style: const TextStyle(fontSize: 17),
          ),
          const SizedBox(height: 18),
          SectionLabel(l.gender),
          const SizedBox(height: 8),
          GenderField(selected: _sex, onChanged: (s) => setState(() => _sex = s)),
          const SizedBox(height: 18),
          SectionLabel(l.birthDate),
          const SizedBox(height: 8),
          BirthDateField(
            key: const Key('editProfile.birthDate'),
            value: _birthDate,
            onOpen: () => FocusManager.instance.primaryFocus?.unfocus(),
            onChanged: (d) => setState(() => _birthDate = d),
          ),
          const SizedBox(height: 18),
          NumberField(
            fieldKey: const Key('editProfile.height'),
            label: l.height,
            suffix: _metric ? 'cm' : 'in',
            controller: _height,
            focusNode: _heightFocus,
            action: TextInputAction.done,
          ),
          const SizedBox(height: 18),
          Text(
            l.editProfileHint,
            style: const TextStyle(fontSize: 14, height: 1.5, color: StillsetColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
