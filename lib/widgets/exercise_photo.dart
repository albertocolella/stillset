import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/exercise.dart';
import '../theme/stillset_theme.dart';
import 'exercise_drawing.dart';
import 'exercise_placeholder.dart';
import 'format.dart';

/// Takes or picks a photo; null if the person cancelled.
typedef PickPhoto = Future<Uint8List?> Function({required bool camera});

abstract final class ExercisePhotos {
  /// Replaced in tests.
  static PickPhoto pick = _pickWithSystem;

  /// Shrunk while picking: big enough for the full-screen view, small enough
  /// for backups.
  static Future<Uint8List?> _pickWithSystem({required bool camera}) async {
    final file = await ImagePicker().pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 80,
      requestFullMetadata: false,
    );
    return file?.readAsBytes();
  }
}

/// The photo of an exercise filling its box, or [placeholder] without one.
class ExercisePhoto extends StatelessWidget {
  const ExercisePhoto({super.key, required this.exercise, required this.placeholder, this.fit = BoxFit.cover});

  final Exercise? exercise;
  final Widget placeholder;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final name = exercise?.photo;
    final file = name == null ? null : AppScope.maybeOf(context)?.store.photoFile(name);
    if (file == null) return placeholder;
    return Image.file(
      file,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

/// The small rounded square with an exercise's photo or, still, its drawing or
/// placeholder. With [onTap] it opens the exercise, apart from its row.
class ExerciseThumbnail extends StatelessWidget {
  const ExerciseThumbnail({super.key, required this.exercise, this.size = 44, this.onTap});

  /// Null for one that is no longer in the list.
  final Exercise? exercise;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final exercise = this.exercise;
    final placeholder = ExercisePlaceholder(exercise: exercise);
    final picture = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: size,
        height: size,
        color: StillsetColors.surfaceRaised,
        child: ExercisePhoto(
          exercise: exercise,
          placeholder: exercise == null
              ? placeholder
              : ExerciseDrawing(
                  exerciseId: exercise.id,
                  sex: AppScope.maybeOf(context)?.profile?.drawings,
                  still: true,
                  placeholder: placeholder,
                ),
        ),
      ),
    );
    if (onTap == null) return picture;
    return Semantics(
      button: true,
      label: exercise == null ? null : context.l10n.viewExercise(context.exerciseName(exercise.id, exercise.name)),
      child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: picture),
    );
  }
}
