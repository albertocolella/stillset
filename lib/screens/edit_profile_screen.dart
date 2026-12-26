import 'package:material_ui/material_ui.dart';

import '../models/profile.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/format.dart';
import '../widgets/profile_fields.dart';

/// Changes the answers of the first launch, or gives what it does not ask:
/// name, gender, birth and height, and the weight until there is one.
/// After that the weight has its own place in Profilo, like the units. What
/// is left empty stays unknown. Pops the [Profile] to save.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile, this.startAtWeight = false});

  final Profile profile;

  /// Opened to give the weight: its field is ready to type in.
  final bool startAtWeight;

  /// Opens the screen; null when nothing was saved.
  static Future<Profile?> open(BuildContext context, Profile profile, {bool startAtWeight = false}) =>
      Navigator.of(context).push(MaterialPageRoute<Profile>(
        builder: (_) => EditProfileScreen(profile: profile, startAtWeight: startAtWeight),
      ));

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  bool get _metric => widget.profile.units == UnitSystem.metric;

  late final _name = TextEditingController(text: widget.profile.name);
  late final String _heightBefore = () {
    final cm = widget.profile.heightCm;
    if (cm == null) return '';
    final shown = _metric ? cm : Units.cmToInch(cm);
    final text = shown.toStringAsFixed(1);
    return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
  }();
  late final _height = TextEditingController(text: _heightBefore);
  final _weight = TextEditingController();
  final _heightFocus = FocusNode();
  final _weightFocus = FocusNode();
  late final bool _asksWeight = widget.profile.weightKg == null;
  late Sex? _sex = widget.profile.sex;
  late BirthDate? _born = widget.profile.birthDate;

  @override
  void initState() {
    super.initState();
    for (final c in [_name, _height, _weight]) {
      c.addListener(() => setState(() {}));
    }
    if (widget.startAtWeight && _asksWeight) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _weightFocus.requestFocus());
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _height.dispose();
    _weight.dispose();
    _heightFocus.dispose();
    _weightFocus.dispose();
    super.dispose();
  }

  void _stopTyping() => FocusManager.instance.primaryFocus?.unfocus();

  /// The number typed, null when the field is empty; [ok] is false when it
  /// is not a number above zero.
  static ({double? value, bool ok}) _read(TextEditingController c) {
    final text = c.text.trim();
    if (text.isEmpty) return (value: null, ok: true);
    final value = double.tryParse(text.replaceAll(',', '.'));
    return (value: value, ok: value != null && value > 0);
  }

  /// The profile as edited, or null while a number makes no sense.
  Profile? get _edited {
    final old = widget.profile;
    final height = _read(_height);
    final weight = _read(_weight);
    if (!height.ok || !weight.ok) return null;
    double? metric(double? v, double Function(double) convert) => v == null || _metric ? v : convert(v);
    return Profile(
      name: _name.text.trim(),
      sex: _sex,
      units: old.units,
      birthDate: _born,
      // Left alone, the height keeps its decimals.
      heightCm: _height.text == _heightBefore ? old.heightCm : metric(height.value, Units.inchToCm),
      weightKg: _asksWeight ? metric(weight.value, Units.lbToKg) : old.weightKg,
      drawingsChoice: old.drawingsChoice,
      colors: old.colors,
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
      // Not a lazy list: the weight can be asked for while below the fold.
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionLabel(l.name),
          const SizedBox(height: 8),
          TextField(
            key: const Key('editProfile.name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            // The height is the next field to type in.
            textInputAction: TextInputAction.next,
            onEditingComplete: _heightFocus.requestFocus,
            style: const TextStyle(fontSize: 17),
          ),
          const SizedBox(height: 18),
          SectionLabel(l.gender),
          const SizedBox(height: 8),
          GenderField(selected: _sex, onChanged: (s) => setState(() => _sex = s)),
          const SizedBox(height: 18),
          Row(
            // A label on two lines leaves the fields level.
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SectionLabel(l.birthDay),
                  const SizedBox(height: 8),
                  BirthDayField(
                    key: const Key('editProfile.birthDay'),
                    value: _born,
                    onOpen: _stopTyping,
                    onChanged: (d) => setState(() => _born = d),
                  ),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SectionLabel(l.birthYear),
                  const SizedBox(height: 8),
                  BirthYearField(
                    key: const Key('editProfile.birthYear'),
                    value: _born,
                    onOpen: _stopTyping,
                    onChanged: (d) => setState(() => _born = d),
                  ),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 18),
          NumberField(
            fieldKey: const Key('editProfile.height'),
            label: l.height,
            suffix: _metric ? 'cm' : 'in',
            controller: _height,
            focusNode: _heightFocus,
            action: _asksWeight ? TextInputAction.next : TextInputAction.done,
          ),
          if (_asksWeight) ...[
            const SizedBox(height: 18),
            NumberField(
              fieldKey: const Key('editProfile.weight'),
              label: l.weight,
              suffix: _metric ? 'kg' : 'lb',
              controller: _weight,
              focusNode: _weightFocus,
              action: TextInputAction.done,
            ),
          ],
          const SizedBox(height: 18),
          Text(
            l.editProfileHint,
            style: const TextStyle(fontSize: 14, height: 1.5, color: StillsetColors.textSecondary),
          ),
        ]),
      ),
    );
  }
}
