/// A small, immutable pattern that can be stamped onto a [LifeGrid].
class LifePattern {
  const LifePattern({
    required this.name,
    required this.width,
    required this.height,
    required this.cells,
  });

  factory LifePattern.fromRows(String name, List<String> rows) {
    final height = rows.length;
    final width = rows.first.length;
    final cells = <int>[];
    for (var y = 0; y < height; y++) {
      final row = rows[y];
      if (row.length != width) {
        throw ArgumentError('Pattern "$name" has inconsistent row widths.');
      }
      for (var x = 0; x < width; x++) {
        if (row[x] == 'O') cells.add(y * width + x);
      }
    }
    return LifePattern(
      name: name,
      width: width,
      height: height,
      cells: List<int>.unmodifiable(cells),
    );
  }

  final String name;
  final int width;
  final int height;

  /// Row-major offsets of live cells.
  final List<int> cells;

  int get population => cells.length;
}

final LifePattern block = LifePattern.fromRows('静物 Block', [
  'OO',
  'OO',
]);

final LifePattern blinker = LifePattern.fromRows('闪烁器 Blinker', [
  'OOO',
]);

final LifePattern glider = LifePattern.fromRows('滑翔机 Glider', [
  '.O.',
  '..O',
  'OOO',
]);

final LifePattern lightweightSpaceship = LifePattern.fromRows(
  '轻量飞船 LWSS',
  [
    '.OOOO',
    'O...O',
    '....O',
    'O..O.',
  ],
);

final LifePattern pulsar = LifePattern.fromRows('脉冲星 Pulsar', [
  '..OOO...OOO..',
  '.............',
  'O....O.O....O',
  'O....O.O....O',
  'O....O.O....O',
  '..OOO...OOO..',
  '.............',
  '..OOO...OOO..',
  'O....O.O....O',
  'O....O.O....O',
  'O....O.O....O',
  '.............',
  '..OOO...OOO..',
]);

final LifePattern gosperGliderGun = LifePattern.fromRows(
  '高斯帕滑翔机枪',
  [
    '........................O...........',
    '......................O.O...........',
    '............OO......OO............OO',
    '...........O...O....OO............OO',
    'OO........O.....O...OO..............',
    'OO........O...O.OO....O.O...........',
    '..........O.....O.......O...........',
    '...........O...O....................',
    '............OO......................',
  ],
);

final LifePattern rPentomino = LifePattern.fromRows('R 五连块', [
  '.OO',
  'OO.',
  '.O.',
]);

final List<LifePattern> lifePatterns = List<LifePattern>.unmodifiable([
  block,
  blinker,
  glider,
  lightweightSpaceship,
  pulsar,
  gosperGliderGun,
  rPentomino,
]);
