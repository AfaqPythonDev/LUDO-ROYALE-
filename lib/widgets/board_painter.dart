import 'dart:math';
import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../logic/board_path.dart';
import '../models/enums.dart';

class BoardPainter extends CustomPainter {
  final List<PlayerColor> activeColors;

  BoardPainter({required this.activeColors});

  @override
  void paint(Canvas canvas, Size size) {
    final double cellSize = size.width / 15.0;

    // 1. Draw Board Outer Frame & Background
    final Paint bgPaint = Paint()..color = AppTheme.surfaceLight;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(16),
      ),
      bgPaint,
    );

    // 2. Draw 4 Home Base Quadrants (6x6 cells each)
    _drawBaseQuadrant(canvas, 0, 0, cellSize, PlayerColor.red);
    _drawBaseQuadrant(canvas, 9, 0, cellSize, PlayerColor.green);
    _drawBaseQuadrant(canvas, 9, 9, cellSize, PlayerColor.yellow);
    _drawBaseQuadrant(canvas, 0, 9, cellSize, PlayerColor.blue);

    // 3. Draw All Path Cells (15x15 grid cells)
    final Paint cellPaint = Paint()..color = AppTheme.boardCell;
    final Paint borderPaint = Paint()
      ..color = AppTheme.surface.withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    for (int r = 0; r < 15; r++) {
      for (int c = 0; c < 15; c++) {
        // Skip base quadrants (0..5, 0..5), (0..5, 9..14), (9..14, 9..14), (9..14, 0..5) and center (6..8, 6..8)
        if ((r < 6 && c < 6) ||
            (r < 6 && c >= 9) ||
            (r >= 9 && c >= 9) ||
            (r >= 9 && c < 6) ||
            (r >= 6 && r <= 8 && c >= 6 && c <= 8)) {
          continue;
        }

        final rect = Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize);
        canvas.drawRect(rect, cellPaint);
        canvas.drawRect(rect, borderPaint);
      }
    }

    // 4. Draw Colored Home Columns
    _drawHomeColumn(canvas, cellSize, PlayerColor.red);
    _drawHomeColumn(canvas, cellSize, PlayerColor.green);
    _drawHomeColumn(canvas, cellSize, PlayerColor.yellow);
    _drawHomeColumn(canvas, cellSize, PlayerColor.blue);

    // 5. Draw Start Cells with Arrows
    _drawStartCell(canvas, cellSize, PlayerColor.red);
    _drawStartCell(canvas, cellSize, PlayerColor.green);
    _drawStartCell(canvas, cellSize, PlayerColor.yellow);
    _drawStartCell(canvas, cellSize, PlayerColor.blue);

    // 6. Draw Safe Cells Stars
    for (final safeIdx in BoardPath.safePathIndices) {
      final cell = BoardPath.mainPath[safeIdx];
      // Skip start cells since they get custom start color & arrow
      if (safeIdx == 0 || safeIdx == 13 || safeIdx == 26 || safeIdx == 39) continue;
      _drawSafeStar(canvas, cell.row.toDouble(), cell.col.toDouble(), cellSize);
    }

    // 7. Draw Center Home Triangles (3x3 grid: rows 6..8, cols 6..8)
    _drawCenterTriangles(canvas, cellSize);
  }

  void _drawBaseQuadrant(Canvas canvas, double col, double row, double cellSize, PlayerColor color) {
    final double x = col * cellSize;
    final double y = row * cellSize;
    final double width = 6 * cellSize;

    // Outer colored base
    final Paint colorPaint = Paint()..color = AppTheme.getPlayerColor(color);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, width, width),
        const Radius.circular(12),
      ),
      colorPaint,
    );

    // Inner White Box
    final Paint innerWhite = Paint()..color = AppTheme.boardCell;
    final double margin = 0.8 * cellSize;
    final double innerSize = width - (2 * margin);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x + margin, y + margin, innerSize, innerSize),
        const Radius.circular(16),
      ),
      innerWhite,
    );

    // 4 Circular token circles in base
    final Paint circlePaint = Paint()
      ..color = AppTheme.getPlayerColor(color).withOpacity(0.25)
      ..style = PaintingStyle.fill;
    final Paint circleBorder = Paint()
      ..color = AppTheme.getPlayerColor(color)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final positions = BoardPath.basePositions[color]!;
    for (final pos in positions) {
      final cx = (pos.col + 0.5) * cellSize;
      final cy = (pos.row + 0.5) * cellSize;
      final radius = cellSize * 0.46;
      canvas.drawCircle(Offset(cx, cy), radius, circlePaint);
      canvas.drawCircle(Offset(cx, cy), radius, circleBorder);
    }
  }

  void _drawHomeColumn(Canvas canvas, double cellSize, PlayerColor color) {
    final Paint paint = Paint()..color = AppTheme.getPlayerColor(color);
    final List<GridCell> homeCells = BoardPath.homeColumns[color]!;
    for (final cell in homeCells) {
      final rect = Rect.fromLTWH(cell.col * cellSize, cell.row * cellSize, cellSize, cellSize);
      canvas.drawRect(rect, paint);
    }
  }

  void _drawStartCell(Canvas canvas, double cellSize, PlayerColor color) {
    GridCell startCell;
    switch (color) {
      case PlayerColor.red:
        startCell = const GridCell(6, 1);
        break;
      case PlayerColor.green:
        startCell = const GridCell(1, 8);
        break;
      case PlayerColor.yellow:
        startCell = const GridCell(8, 13);
        break;
      case PlayerColor.blue:
        startCell = const GridCell(13, 6);
        break;
    }

    final Paint bgPaint = Paint()..color = AppTheme.getPlayerColor(color);
    final rect = Rect.fromLTWH(startCell.col * cellSize, startCell.row * cellSize, cellSize, cellSize);
    canvas.drawRect(rect, bgPaint);

    // Draw gold star on start cell
    _drawSafeStar(canvas, startCell.row.toDouble(), startCell.col.toDouble(), cellSize, color: AppTheme.textPrimary);
  }

  void _drawSafeStar(Canvas canvas, double row, double col, double cellSize, {Color color = AppTheme.accent}) {
    final double cx = (col + 0.5) * cellSize;
    final double cy = (row + 0.5) * cellSize;
    final double radius = cellSize * 0.35;

    final Paint starPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final Path path = Path();
    final double innerRadius = radius * 0.45;
    const double step = pi / 5;

    for (int i = 0; i < 10; i++) {
      final double r = i.isEven ? radius : innerRadius;
      final double x = cx + r * sin(i * step);
      final double y = cy - r * cos(i * step);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, starPaint);
  }

  void _drawCenterTriangles(Canvas canvas, double cellSize) {
    final double left = 6 * cellSize;
    final double top = 6 * cellSize;
    final double right = 9 * cellSize;
    final double bottom = 9 * cellSize;
    final double cx = 7.5 * cellSize;
    final double cy = 7.5 * cellSize;

    void drawTri(Path path, Color color) {
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(
        path,
        Paint()
          ..color = AppTheme.surface
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    // Left Tri (Red)
    drawTri(Path()..moveTo(left, top)..lineTo(cx, cy)..lineTo(left, bottom)..close(), AppTheme.playerRed);
    // Top Tri (Green)
    drawTri(Path()..moveTo(left, top)..lineTo(right, top)..lineTo(cx, cy)..close(), AppTheme.playerGreen);
    // Right Tri (Yellow)
    drawTri(Path()..moveTo(right, top)..lineTo(right, bottom)..lineTo(cx, cy)..close(), AppTheme.playerYellow);
    // Bottom Tri (Blue)
    drawTri(Path()..moveTo(left, bottom)..lineTo(right, bottom)..lineTo(cx, cy)..close(), AppTheme.playerBlue);
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => false;
}
