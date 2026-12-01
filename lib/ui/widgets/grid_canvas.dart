import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show PointMode;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../engine/simulation_controller.dart';

class GridCanvas extends StatefulWidget {
  const GridCanvas({super.key, required this.controller});

  final SimulationController controller;

  @override
  State<GridCanvas> createState() => _GridCanvasState();
}

class _GridCanvasState extends State<GridCanvas> {
  (int, int)? _lastCell;

  @override
  Widget build(BuildContext context) {
    final palette = Theme.of(context).extension<LifePalette>()!;
    return ValueListenableBuilder<int>(
      valueListenable: widget.controller.size,
      builder: (context, gridSize, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final maxSide = math.min(
              constraints.maxWidth,
              constraints.maxHeight.isFinite
                  ? constraints.maxHeight
                  : constraints.maxWidth,
            );
            final cell = (maxSide / gridSize).clamp(1.0, 48.0);
            final board = cell * gridSize;

            return Center(
              child: Semantics(
                label: '生命游戏棋盘',
                hint: '点击切换细胞，拖动连续绘制',
                child: SizedBox.square(
                  dimension: board,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.precise,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapUp: (details) =>
                          _toggleCell(details.localPosition, cell, gridSize),
                      onPanStart: (details) {
                        final cellPos = _cellAt(
                          details.localPosition,
                          cell,
                          gridSize,
                        );
                        if (cellPos == null) return;
                        widget.controller.beginStroke();
                        _lastCell = cellPos;
                        _paintLine(cellPos, cellPos);
                      },
                      onPanUpdate: (details) {
                        final cellPos = _cellAt(
                          details.localPosition,
                          cell,
                          gridSize,
                        );
                        if (cellPos == null) return;
                        final previous = _lastCell ?? cellPos;
                        _paintLine(previous, cellPos);
                        _lastCell = cellPos;
                      },
                      onPanEnd: (_) => _lastCell = null,
                      onPanCancel: () => _lastCell = null,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: Size.square(board),
                          painter: LifePainter(
                            controller: widget.controller,
                            palette: palette,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _toggleCell(Offset local, double cell, int gridSize) {
    final position = _cellAt(local, cell, gridSize);
    if (position == null) return;
    widget.controller.toggleCell(position.$1, position.$2);
  }

  (int, int)? _cellAt(Offset local, double cell, int gridSize) {
    final x = (local.dx / cell).floor();
    final y = (local.dy / cell).floor();
    if (x < 0 || x >= gridSize || y < 0 || y >= gridSize) return null;
    return (x, y);
  }

  void _paintLine((int, int) from, (int, int) to) {
    final alive = widget.controller.tool.value == ToolMode.draw;
    final cells = <(int, int)>[];

    var x0 = from.$1;
    var y0 = from.$2;
    final x1 = to.$1;
    final y1 = to.$2;
    final dx = (x1 - x0).abs();
    final dy = (y1 - y0).abs();
    final sx = x0 < x1 ? 1 : -1;
    final sy = y0 < y1 ? 1 : -1;
    var error = dx - dy;

    while (true) {
      cells.add((x0, y0));
      if (x0 == x1 && y0 == y1) break;
      final doubled = error * 2;
      if (doubled > -dy) {
        error -= dy;
        x0 += sx;
      }
      if (doubled < dx) {
        error += dx;
        y0 += sy;
      }
    }

    widget.controller.paintCells(cells, alive: alive);
  }
}

class LifePainter extends CustomPainter {
  LifePainter({required this.controller, required this.palette})
      : gridLength = controller.grid.length,
        super(repaint: controller.revision);

  final SimulationController controller;
  final LifePalette palette;
  final int gridLength;
  Float32List _buffer = Float32List(0);

  @override
  void paint(Canvas canvas, Size size) {
    final grid = controller.grid;
    final cell = size.width / grid.width;

    if (_buffer.length < grid.length * 2) {
      _buffer = Float32List(grid.length * 2);
    }

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = palette.canvas,
    );

    final linePaint = Paint()
      ..color = palette.gridLine
      ..strokeWidth = 1;

    for (var i = 8; i < grid.width; i += 8) {
      final offset = i * cell;
      canvas.drawLine(
          Offset(offset, 0), Offset(offset, size.height), linePaint);
      canvas.drawLine(Offset(0, offset), Offset(size.width, offset), linePaint);
    }

    var count = 0;
    for (var y = 0; y < grid.height; y++) {
      final row = y * grid.width;
      for (var x = 0; x < grid.width; x++) {
        if (grid.cells[row + x] == 0) continue;
        _buffer[count * 2] = (x + 0.5) * cell;
        _buffer[count * 2 + 1] = (y + 0.5) * cell;
        count++;
      }
    }

    if (count > 0) {
      canvas.drawRawPoints(
        PointMode.points,
        Float32List.sublistView(_buffer, 0, count * 2),
        Paint()
          ..color = palette.cell
          ..strokeWidth = cell
          ..strokeCap = StrokeCap.square
          ..isAntiAlias = false,
      );
    }

    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = palette.gridLine
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant LifePainter oldDelegate) {
    return oldDelegate.controller != controller ||
        oldDelegate.palette != palette ||
        oldDelegate.gridLength != gridLength;
  }
}
