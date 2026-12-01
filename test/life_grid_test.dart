import 'package:flutter_test/flutter_test.dart';
import 'package:life_game/domain/life_grid.dart';
import 'package:life_game/domain/patterns.dart';

LifeGrid gridFromRows(List<String> rows, {bool wrap = false}) {
  final grid = LifeGrid(
    rows.first.length,
    rows.length,
    wrap: wrap,
  );
  for (var y = 0; y < rows.length; y++) {
    for (var x = 0; x < rows[y].length; x++) {
      if (rows[y][x] == 'O') grid.setAlive(x, y, true);
    }
  }
  return grid;
}

String render(LifeGrid grid) {
  final buffer = StringBuffer();
  for (var y = 0; y < grid.height; y++) {
    for (var x = 0; x < grid.width; x++) {
      buffer.write(grid.isAlive(x, y) ? 'O' : '.');
    }
    if (y != grid.height - 1) buffer.write('\n');
  }
  return buffer.toString();
}

void main() {
  test('block is a still life', () {
    final grid = gridFromRows([
      '.....',
      '.OO..',
      '.OO..',
      '.....',
      '.....',
    ]);
    final before = render(grid);

    for (var i = 0; i < 10; i++) {
      grid.step();
    }

    expect(render(grid), before);
    expect(grid.generation, 10);
  });

  test('blinker oscillates with period two', () {
    final grid = gridFromRows([
      '.....',
      '.....',
      '.OOO.',
      '.....',
      '.....',
    ]);

    grid.step();
    expect(
      render(grid),
      [
        '.....',
        '..O..',
        '..O..',
        '..O..',
        '.....',
      ].join('\n'),
    );

    grid.step();
    expect(
      render(grid),
      [
        '.....',
        '.....',
        '.OOO.',
        '.....',
        '.....',
      ].join('\n'),
    );
  });

  test('glider translates one cell diagonally every four generations', () {
    final grid = LifeGrid(12, 12);
    grid.loadPattern(glider, centerX: 5, centerY: 5);

    final before = <(int, int)>[];
    for (var y = 0; y < grid.height; y++) {
      for (var x = 0; x < grid.width; x++) {
        if (grid.isAlive(x, y)) before.add((x, y));
      }
    }

    for (var i = 0; i < 4; i++) {
      grid.step();
    }

    for (final (x, y) in before) {
      expect(grid.isAlive(x + 1, y + 1), isTrue,
          reason: 'expected ($x,$y) to move to (${x + 1},${y + 1})');
    }
    expect(grid.population, before.length);
  });

  test('wrap mode counts neighbours across the edge', () {
    final grid = LifeGrid(5, 5);
    grid.setAlive(4, 0, true);

    expect(grid.neighbourCount(0, 0), 0);

    grid.wrap = true;
    expect(grid.neighbourCount(0, 0), 1);
  });

  test('loadPattern centres the pattern', () {
    final grid = LifeGrid(9, 9);
    grid.loadPattern(block);

    expect(grid.isAlive(3, 3), isTrue);
    expect(grid.isAlive(4, 3), isTrue);
    expect(grid.isAlive(3, 4), isTrue);
    expect(grid.isAlive(4, 4), isTrue);
    expect(grid.population, 4);
  });

  test('clear resets population and generation', () {
    final grid = LifeGrid(4, 4);
    grid.setAlive(0, 0, true);
    grid.setAlive(1, 0, true);
    grid.setAlive(0, 1, true);
    grid.setAlive(1, 1, true);
    grid.step();

    expect(grid.population, 4);

    grid.clear();
    expect(grid.population, 0);
    expect(grid.generation, 0);
  });
}
