import 'dart:math';

import 'package:flutter/foundation.dart';

import '../domain/life_grid.dart';
import '../domain/life_rules.dart';
import '../domain/patterns.dart';

enum ToolMode { draw, erase }

typedef LifeStats = ({int generation, int population});

/// Owns the board and exposes fine-grained notifiers so the canvas can repaint
/// without rebuilding the widget tree.
class SimulationController {
  SimulationController({
    int size = 60,
    LifeRule rule = LifeRule.conway,
    bool wrap = false,
    int? seed,
  }) : _grid = LifeGrid(size, size, rule: rule, wrap: wrap) {
    _grid.randomize(random: seed == null ? null : Random(seed));
    _syncStats();
  }

  static const int maxUndo = 24;

  LifeGrid _grid;
  final List<LifeGrid> _undo = [];

  /// Incremented on every visible board change. The painter listens to this.
  final ValueNotifier<int> revision = ValueNotifier<int>(0);

  final ValueNotifier<LifeStats> stats =
      ValueNotifier<LifeStats>((generation: 0, population: 0));
  final ValueNotifier<bool> running = ValueNotifier<bool>(false);
  final ValueNotifier<bool> canUndo = ValueNotifier<bool>(false);
  final ValueNotifier<double> speed = ValueNotifier<double>(12);
  final ValueNotifier<bool> wrap = ValueNotifier<bool>(false);
  final ValueNotifier<int> size = ValueNotifier<int>(60);
  final ValueNotifier<ToolMode> tool = ValueNotifier<ToolMode>(ToolMode.draw);

  LifeGrid get grid => _grid;

  int get generation => _grid.generation;

  int get population => _grid.population;

  bool get isRunning => running.value;

  void play() {
    if (running.value) return;
    running.value = true;
  }

  void pause() {
    if (!running.value) return;
    running.value = false;
  }

  void togglePlay() => running.value = !running.value;

  /// Advance one generation during playback. Playback steps are not undoable.
  void advance() {
    _grid.step();
    _bump();
  }

  /// Manual single step: pauses first and records an undo point.
  void stepOnce() {
    pause();
    _pushUndo();
    _grid.step();
    _bump();
  }

  void randomize({double density = 0.28, Random? random}) {
    _pushUndo();
    _grid.randomize(density: density, random: random);
    _bump();
  }

  void clear() {
    _pushUndo();
    _grid.clear();
    _bump();
  }

  void toggleCell(int x, int y) {
    if (!_inside(x, y)) return;
    _pushUndo();
    _grid.toggle(x, y);
    _bump();
  }

  /// Call once at the start of a drag so the whole stroke shares one undo step.
  void beginStroke() => _pushUndo();

  void paintCells(Iterable<(int, int)> cells, {required bool alive}) {
    var changed = false;
    for (final (x, y) in cells) {
      if (!_inside(x, y)) continue;
      if (_grid.isAlive(x, y) == alive) continue;
      _grid.setAlive(x, y, alive);
      changed = true;
    }
    if (changed) _bump();
  }

  void loadPattern(LifePattern pattern) {
    _pushUndo();
    _grid.clear();
    _grid.loadPattern(pattern);
    _bump();
  }

  void undo() {
    if (_undo.isEmpty) return;
    final snapshot = _undo.removeLast();
    if (snapshot.width == _grid.width && snapshot.height == _grid.height) {
      _grid.restore(snapshot);
    } else {
      _grid = snapshot.copy();
      size.value = _grid.width;
    }
    canUndo.value = _undo.isNotEmpty;
    _bump();
  }

  void setSpeed(double value) {
    speed.value = value.clamp(1, 60).toDouble();
  }

  void setWrap(bool value) {
    wrap.value = value;
    _grid.wrap = value;
  }

  void resize(int newSize) {
    if (newSize == _grid.width) return;
    _pushUndo();
    _grid = LifeGrid(newSize, newSize, rule: _grid.rule, wrap: wrap.value);
    _grid.randomize();
    size.value = newSize;
    _bump();
  }

  void _pushUndo() {
    _undo.add(_grid.copy());
    if (_undo.length > maxUndo) _undo.removeAt(0);
    canUndo.value = true;
  }

  void _bump() {
    revision.value++;
    _syncStats();
  }

  void _syncStats() {
    stats.value = (generation: _grid.generation, population: _grid.population);
  }

  bool _inside(int x, int y) =>
      x >= 0 && x < _grid.width && y >= 0 && y < _grid.height;

  void dispose() {
    revision.dispose();
    stats.dispose();
    running.dispose();
    canUndo.dispose();
    speed.dispose();
    wrap.dispose();
    size.dispose();
    tool.dispose();
  }
}
