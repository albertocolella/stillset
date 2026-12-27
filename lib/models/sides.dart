/// One side of the body.
enum BodySide {
  left,
  right;

  BodySide get other => this == left ? right : left;

  static BodySide? fromName(Object? name) => BodySide.values.where((s) => s.name == name).firstOrNull;
}

/// How an exercise uses the two sides.
enum SideMode {
  /// All the reps of a set on one side, then on the other.
  oneAtATime('one_at_a_time'),

  /// The side changes at every rep: the reps are the total of the two.
  alternating('alternating'),

  /// Not split: both sides together, or counted by the person.
  together('together');

  const SideMode(this.code);

  /// The value saved in JSON.
  final String code;

  static SideMode? fromCode(Object? code) => SideMode.values.where((m) => m.code == code).firstOrNull;
}

/// The sides to train.
enum SideChoice {
  left,
  both,
  right;

  /// The only side to train, null for both.
  BodySide? get only => switch (this) { left => BodySide.left, both => null, right => BodySide.right };

  static SideChoice? fromName(Object? name) => SideChoice.values.where((s) => s.name == name).firstOrNull;
}

/// What "right" and "left" are about, to say "Gamba destra".
enum Limb { legs, arms, trunk }

typedef ExerciseSides = ({SideMode mode, Limb limb});

/// What the person chose in Profilo for every exercise.
class SidePrefs {
  const SidePrefs({this.first = BodySide.right, this.legs = SideChoice.both, this.arms = SideChoice.both});

  /// The side to start from.
  final BodySide first;
  final SideChoice legs;
  final SideChoice arms;

  SideChoice forLimb(Limb limb) => switch (limb) {
        Limb.legs => legs,
        Limb.arms => arms,
        Limb.trunk => SideChoice.both,
      };

  SidePrefs copyWith({BodySide? first, SideChoice? legs, SideChoice? arms}) =>
      SidePrefs(first: first ?? this.first, legs: legs ?? this.legs, arms: arms ?? this.arms);

  Map<String, Object?> toJson() => {'first': first.name, 'legs': legs.name, 'arms': arms.name};

  factory SidePrefs.fromJson(Object? json) {
    if (json is! Map) return const SidePrefs();
    return SidePrefs(
      first: BodySide.fromName(json['first']) ?? BodySide.right,
      legs: SideChoice.fromName(json['legs']) ?? SideChoice.both,
      arms: SideChoice.fromName(json['arms']) ?? SideChoice.both,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SidePrefs && other.first == first && other.legs == legs && other.arms == arms;

  @override
  int get hashCode => Object.hash(first, legs, arms);
}
