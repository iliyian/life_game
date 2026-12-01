import 'dart:math';
import 'dart:typed_data';

import 'life_rules.dart';
import 'patterns.dart';

/// A mutable, row-major Life board with a reusable second buffer.
///
/// The grid deliberately has no Flutter dependency so the simulation can be
/// unit tested without a widget tree.
class LifeGrid {
  LifeGrid(
    this.width,
    this.height, {
    this.rule = LifeRule.conway,
    this.wrap = false,
  })  : assert(width > 0),
        assert(height > 0),
        _cells = Uint8List(width * height),
        _next = Uint8List(width * height);

  final int width;
  final int height;
  final LifeRule rule;

  /// When true the board behaves as a torus; edges wrap around.
  bool wrap;

  Uint8List _cells;
  Uint8List _next;
  int _generation = 0;

  int get length => width * height;
  int get generation => _generation;

  /// Live cells as a row-major bitmap. Treat as read-only.
  Uint8List get cells => _cells;

  bool isAlive(int x, int y) {
    if (!_inside(x, y)) return false;
    return _cells[y * width + x] != 0;
  }

  void setAlive(int x, int y, bool alive) {
    if (!_inside(x, y)) return;
    _cells[y * width + x] = alive ? 1 : 0;
  }

  void toggle(int x, int y) {
    if (!_inside(x, y)) return;
    final index = y * width + x;
    _cells[index] = _cells[index] == 0 ? 1 : 0;
  }

  bool _inside(int x, int y) => x >= 0 && x < width && y >= 0 && y < height;

  int get population {
    var total = 0;
    for (var i = 0; i < _cells.length; i++) {
      total += _cells[i];
    }
    return total;
  }

  /// Number of live neighbours around [x], [y].
  ///
  /// Exposed for tests and for future rules that need a weighted count.
  int neighbourCount(int x, int y) {
    var count = 0;
    for (var dy = -1; dy <= 1; dy++) {
      for (var dx = -1; dx <= 1; dx++) {
        if (dx == 0 && dy == 0) continue;
        var nx = x + dx;
        var ny = y + dy;
        if (wrap) {
          nx = (nx + width) % width;
          ny = (ny + height) % height;
        } else if (nx < 0 || nx >= width || ny < 0 || ny >= height) {
          continue;
        }
        count += _cells[ny * width + nx];
      }
    }
    return count;
  }

  void clear() {
    _cells.fillRange(0, _cells.length, 0);
    _generation = 0;
  }

  void randomize({double density = 0.28, Random? random}) {
    final rng = random ?? Random();
    final clamped = density.clamp(0.0, 1.0);
    for (var i = 0; i < _cells.length; i++) {
      _cells[i] = rng.nextDouble() < clamped ? 1 : 0;
    }
    _generation = 0;
  }

  /// Advance one generation in place using the two pre-allocated buffers.
  void step() {
    for (var y = 0; y < height; y++) {
      final row = y * width;
      for (var x = 0; x < width; x++) {
        final index = row + x;
        final alive = _cells[index] != 0;
        final neighbours = neighbourCount(x, y);
        _next[index] = rule.next(alive: alive, neighbours: neighbours) ? 1 : 0;
      }
    }
    final swap = _cells;
    _cells = _next;
    _next = swap;
    _generation++;
  }

  /// Stamp [pattern] centred on ([centerX], [centerY]).
  void loadPattern(LifePattern pattern, {int? centerX, int? centerY}) {
    final cx = centerX ?? width ~/ 2;
    final cy = centerY ?? height ~/ 2;
    final originX = cx - pattern.width ~/ 2;
    final originY = cy - pattern.height ~/ 2;
    for (final index in pattern.cells) {
      final x = index % pattern.width;
      final y = index ~/ pattern.width;
      setAlive(originX + x, originY + y, true);
    }
    _generation = 0;
  }

  LifeGrid copy() {
    final clone = LifeGrid(width, height, rule: rule, wrap: wrap)
      .._generation = _generation;
    clone._cells.setAll(0, _cells);
    return clone;
  }

  /// Restore this grid from [snapshot]. Dimensions must match.
  void restore(LifeGrid snapshot) {
    if (snapshot.width != width || snapshot.height != height) return;
    _cells.setAll(0, snapshot._cells);
    _generation = snapshot._generation;
  }
}
