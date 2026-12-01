/// A Life-like cellular automaton rule in B/S notation.
///
/// The classic Conway rule is B3/S23: a dead cell is born with exactly three
/// live neighbours, and a live cell survives with two or three.
class LifeRule {
  const LifeRule({required this.birth, required this.survive});

  final Set<int> birth;
  final Set<int> survive;

  static const LifeRule conway = LifeRule(birth: {3}, survive: {2, 3});
  static const LifeRule highLife = LifeRule(birth: {3, 6}, survive: {2, 3});

  bool next({required bool alive, required int neighbours}) {
    return alive ? survive.contains(neighbours) : birth.contains(neighbours);
  }
}
