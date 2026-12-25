import 'workout_engine.dart';

/// What the buttons of the workout's notifications do.
enum WorkoutAction {
  pause,
  resume,

  /// "Fatto" on a set with reps.
  done,

  /// Ends a rest early.
  skip,

  /// Starts the workout once the warm-up is over.
  start,
}

/// The buttons for a step: the few things one may want to do without opening
/// the app. [timed] is false for a set with reps.
List<WorkoutAction> actionsFor(StepKind kind, {required bool timed, bool paused = false}) => switch (kind) {
      StepKind.warmUpDone => const [WorkoutAction.start],
      _ when paused => const [WorkoutAction.resume],
      StepKind.work => timed ? const [WorkoutAction.pause] : const [WorkoutAction.done],
      StepKind.restSet || StepKind.restExercise => const [WorkoutAction.pause, WorkoutAction.skip],
      StepKind.ready => const [WorkoutAction.pause],
    };

/// A tap on one of the buttons, with the step its notification was about.
class WorkoutTap {
  const WorkoutTap(this.action, this.stepKey);

  final WorkoutAction action;
  final String stepKey;

  static WorkoutTap? parse(String? action, String? stepKey) => switch (WorkoutAction.values.asNameMap()[action]) {
        final a? when stepKey != null => WorkoutTap(a, stepKey),
        _ => null,
      };

  /// Brings [engine] up to [now], then does what the button says. "Fatto"
  /// and "Salta" count only for the step they were shown on: a second tap, or
  /// one that comes just as the rest ends, must not skip the next set.
  void apply(WorkoutEngine engine, DateTime now) {
    engine.tick(now);
    final step = engine.step;
    if (step == null) return;
    final sameStep = engine.stepKey(engine.stepIndex) == stepKey && !engine.isPaused;
    switch (action) {
      case WorkoutAction.pause:
        if (!engine.isWarmUpDone) engine.pause(now);
      case WorkoutAction.resume:
        engine.resume(now);
      case WorkoutAction.done:
        if (sameStep && step.kind == StepKind.work && !step.isTimed) engine.done(now);
      case WorkoutAction.skip:
        if (sameStep && step.isRest) engine.next(now);
      case WorkoutAction.start:
        engine.startAfterWarmUp(now);
    }
  }
}
