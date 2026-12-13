enum RotationDirection {
  up(0),
  right(0.25),
  down(0.5),
  left(0.75);

  const RotationDirection(this.turns);

  final double turns;

  RotationDirection get opposite => switch (this) {
        RotationDirection.up => RotationDirection.down,
        RotationDirection.right => RotationDirection.left,
        RotationDirection.down => RotationDirection.up,
        RotationDirection.left => RotationDirection.right,
      };
}
