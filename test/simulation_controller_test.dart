import 'package:flutter_test/flutter_test.dart';
import 'package:life_game/domain/patterns.dart';
import 'package:life_game/engine/simulation_controller.dart';

void main() {
  test('toggleCell flips a cell and undo restores it', () {
    final controller = SimulationController(seed: 1);
    final before = controller.population;
    final wasAlive = controller.grid.isAlive(0, 0);

    controller.toggleCell(0, 0);
    expect(controller.grid.isAlive(0, 0), !wasAlive);
    expect(controller.canUndo.value, isTrue);

    controller.undo();
    expect(controller.grid.isAlive(0, 0), wasAlive);
    expect(controller.population, before);
  });

  test('stepOnce pauses playback and advances one generation', () {
    final controller = SimulationController(seed: 2);
    controller.play();
    expect(controller.running.value, isTrue);

    controller.stepOnce();
    expect(controller.running.value, isFalse);
    expect(controller.generation, 1);
  });

  test('loadPattern replaces the board and resets the generation', () {
    final controller = SimulationController(seed: 3);
    controller.advance();
    expect(controller.generation, 1);

    controller.loadPattern(glider);
    expect(controller.generation, 0);
    expect(controller.population, glider.population);
  });

  test('resize changes the board and undo restores the previous size', () {
    final controller = SimulationController(size: 60, seed: 4);
    controller.resize(90);

    expect(controller.size.value, 90);
    expect(controller.grid.width, 90);

    controller.undo();
    expect(controller.size.value, 60);
    expect(controller.grid.width, 60);
  });

  test('paintCells batches a stroke into one undo step', () {
    final controller = SimulationController(seed: 5);
    controller.clear();
    final undoDepthBefore = controller.canUndo.value;

    controller.beginStroke();
    controller.paintCells(const [(1, 1), (2, 1), (3, 1)], alive: true);
    expect(controller.population, 3);

    controller.undo();
    expect(controller.population, 0);
    expect(undoDepthBefore, isTrue);
  });
}
