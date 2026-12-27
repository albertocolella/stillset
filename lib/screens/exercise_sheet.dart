import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../theme/stillset_theme.dart';
import '../widgets/common.dart';
import '../widgets/equipment_field.dart';
import '../widgets/exercise_photo.dart';
import '../widgets/format.dart';

/// What the sheet did: saved [exercise], or deleted it.
typedef ExerciseSheetResult = ({Exercise exercise, bool deleted});

/// Creates one of the person's own exercises, or changes and deletes
/// [exercise].
Future<ExerciseSheetResult?> showExerciseSheet(BuildContext context, {Exercise? exercise, String name = ''}) {
  final state = AppScope.of(context);
  return showModalBottomSheet<ExerciseSheetResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: StillsetColors.surface,
    builder: (_) => AppScope(state: state, child: _ExerciseSheet(exercise: exercise, initialName: name)),
  );
}

/// Asks before deleting one of the person's own exercises, naming the
/// routines that keep it.
Future<bool> confirmDeleteExercise(BuildContext context, Exercise exercise) async {
  final l = context.l10n;
  final routines = AppScope.of(context).routinesWith(exercise.id);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.deleteExerciseTitle),
      content: Text([
        l.deleteExerciseBody(exercise.name),
        if (routines.isNotEmpty) l.deleteExerciseInRoutines(routines.map((r) => r.name).join(', ')),
      ].join('\n\n')),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        TextButton(
          key: const Key('exercise.delete.confirm'),
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: StillsetColors.danger),
          child: Text(l.delete),
        ),
      ],
    ),
  );
  return ok ?? false;
}

class _ExerciseSheet extends StatefulWidget {
  const _ExerciseSheet({this.exercise, required this.initialName});

  final Exercise? exercise;
  final String initialName;

  @override
  State<_ExerciseSheet> createState() => _ExerciseSheetState();
}

class _ExerciseSheetState extends State<_ExerciseSheet> {
  late final _name = TextEditingController(text: widget.exercise?.name ?? widget.initialName);
  final _equipment = GlobalKey<EquipmentFieldState>();
  late Muscle _muscle = widget.exercise?.primaryMuscles.firstOrNull ?? Muscle.quadriceps;

  /// None on a new one: it counts as strength.
  late final Set<ExerciseType> _types = switch (widget.exercise) {
    final e? when e.ownTypes.isNotEmpty || e.category != null => {...e.types},
    _ => {},
  };
  bool _typesChanged = false;

  /// The photo saved with the exercise, until it is taken off.
  late String? _savedPhoto = widget.exercise?.photo;

  /// A photo just taken or picked, not saved yet.
  Uint8List? _newPhoto;
  bool _saving = false;

  bool get _hasPhoto => _newPhoto != null || _savedPhoto != null;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto({required bool camera}) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.photoFailed;
    try {
      final bytes = await ExercisePhotos.pick(camera: camera);
      if (bytes != null && mounted) setState(() => _newPhoto = bytes);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final state = AppScope.of(context);
    final equipment = _equipment.currentState!.value;
    final types = [for (final t in ExerciseType.values) if (_types.contains(t)) t];
    final old = widget.exercise;
    final Exercise saved;
    if (old == null) {
      saved = await state.addCustomExercise(
        name: _name.text,
        muscle: _muscle,
        equipment: equipment,
        types: types,
        photo: _newPhoto,
      );
    } else {
      saved = await state.updateCustomExercise(
        Exercise(
          id: old.id,
          name: _name.text.trim(),
          category: _typesChanged ? Exercise.categoryFor(types) : old.category,
          ownTypes: _typesChanged ? types : old.ownTypes,
          equipment: equipment,
          // Imported exercises can have more than the main muscle.
          primaryMuscles: [_muscle, ...old.primaryMuscles.skip(1).where((m) => m != _muscle)],
          secondaryMuscles: old.secondaryMuscles,
          custom: true,
          photo: _savedPhoto,
        ),
        newPhoto: _newPhoto,
      );
    }
    if (mounted) Navigator.of(context).pop((exercise: saved, deleted: false));
  }

  Future<void> _delete() async {
    final state = AppScope.of(context);
    final exercise = widget.exercise!;
    if (!await confirmDeleteExercise(context, exercise)) return;
    await state.deleteCustomExercise(exercise);
    if (mounted) Navigator.of(context).pop((exercise: exercise, deleted: true));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = Fmt.of(context);
    final isNew = widget.exercise == null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 8, 8),
              child: Row(
                children: [
                  Expanded(child: Text(isNew ? l.newExercise : l.editExercise, style: StillsetFonts.heading(22))),
                  if (!isNew)
                    IconButton(
                      key: const Key('exercise.delete'),
                      tooltip: l.deleteExercise,
                      onPressed: _delete,
                      icon: Icon(Icons.delete_outline_rounded, color: StillsetColors.danger),
                    )
                  else
                    IconButton(
                      tooltip: l.close,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded, color: StillsetColors.textSecondary),
                    ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        _photoTile(),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionLabel(l.photoOptional),
                              const SizedBox(height: 4),
                              Wrap(
                                spacing: 8,
                                children: [
                                  _photoButton(
                                    const Key('photo.camera'),
                                    Icons.photo_camera_outlined,
                                    l.photoTake,
                                    () => _pickPhoto(camera: true),
                                  ),
                                  _photoButton(
                                    const Key('photo.gallery'),
                                    Icons.photo_library_outlined,
                                    l.photoChoose,
                                    () => _pickPhoto(camera: false),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SectionLabel(l.exerciseNameLabel),
                    const SizedBox(height: 8),
                    TextField(
                      key: const Key('create.name'),
                      controller: _name,
                      textCapitalization: TextCapitalization.sentences,
                      // What follows is chosen, not typed.
                      textInputAction: TextInputAction.next,
                      onEditingComplete: () => FocusManager.instance.primaryFocus?.unfocus(),
                      onChanged: (_) => setState(() {}),
                    ),
                    const SizedBox(height: 16),
                    SectionLabel(l.mainMuscle),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<Muscle>(
                      isExpanded: true,
                      initialValue: _muscle,
                      items: [
                        for (final m in [...Muscle.values]..sort((a, b) => fmt.muscle(a).compareTo(fmt.muscle(b))))
                          DropdownMenuItem(value: m, child: Text(fmt.muscle(m))),
                      ],
                      onChanged: (m) => setState(() => _muscle = m ?? _muscle),
                    ),
                    const SizedBox(height: 16),
                    SectionLabel(l.typeOptional),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [for (final t in ExerciseType.values) _typeChip(t, fmt.type(t))],
                    ),
                    const SizedBox(height: 16),
                    SectionLabel(l.equipmentOptional),
                    const SizedBox(height: 8),
                    EquipmentField(
                      key: _equipment,
                      initial: widget.exercise?.equipment ?? const [],
                      known: AppScope.of(context).ownEquipment,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: GradientButton(
                label: isNew ? l.createExercise : l.save,
                onPressed: _saving || _name.text.trim().isEmpty ? null : _save,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeChip(ExerciseType type, String label) {
    final on = _types.contains(type);
    final accent = StillsetColors.work;
    return FilterChip(
      key: Key('create.type.${type.name}'),
      label: Text(label),
      labelStyle: TextStyle(color: on ? accent : const Color(0xFFD4D4D8), fontWeight: on ? FontWeight.w600 : null),
      selected: on,
      showCheckmark: false,
      selectedColor: accent.withValues(alpha: 0.14),
      side: on ? BorderSide(color: accent.withValues(alpha: 0.4)) : null,
      onSelected: (_) => setState(() {
        _typesChanged = true;
        if (!_types.remove(type)) _types.add(type);
      }),
    );
  }

  Widget _photoTile() {
    const placeholder = Icon(Icons.add_a_photo_outlined, size: 28, color: StillsetColors.textTertiary);
    return Stack(
      children: [
        Material(
          color: StillsetColors.surfaceRaised,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _pickPhoto(camera: false),
            child: SizedBox.square(
              dimension: 104,
              child: switch (_newPhoto) {
                final bytes? => Image.memory(bytes, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder),
                null => ExercisePhoto(exercise: widget.exercise?.withPhoto(_savedPhoto), placeholder: placeholder),
              },
            ),
          ),
        ),
        if (_hasPhoto)
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              key: const Key('photo.remove'),
              tooltip: context.l10n.photoRemove,
              onPressed: () => setState(() => _savedPhoto = _newPhoto = null),
              visualDensity: VisualDensity.compact,
              icon: const CircleAvatar(
                radius: 12,
                backgroundColor: StillsetColors.background,
                child: Icon(Icons.close_rounded, size: 16, color: StillsetColors.textPrimary),
              ),
            ),
          ),
      ],
    );
  }

  Widget _photoButton(Key key, IconData icon, String label, VoidCallback onPressed) => OutlinedButton.icon(
        key: key,
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: StillsetColors.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          side: const BorderSide(color: StillsetColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: Icon(icon, size: 18, color: StillsetColors.work),
        label: Text(label),
      );
}
