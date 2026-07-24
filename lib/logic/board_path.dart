import 'dart:math';
import '../models/enums.dart';

class GridCell {
  final double row;
  final double col;
  const GridCell(this.row, this.col);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GridCell &&
          runtimeType == other.runtimeType &&
          row == other.row &&
          col == other.col;

  @override
  int get hashCode => row.hashCode ^ col.hashCode;
}

class BoardPath {
  static const int mainPathLength = 52;
  static const int maxStepCount = 56; // 0=base, 1..51=path, 52..56=homeCol & finished

  // 8 Safe Star Cell Indices on mainPath
  static const List<int> safePathIndices = [0, 8, 13, 21, 26, 34, 39, 47];

  // Main 52-cell board loop starting from Red Start (6,1)
  static const List<GridCell> mainPath = [
    GridCell(6, 1),   // 0 [Red Start - Star]
    GridCell(6, 2),   // 1
    GridCell(6, 3),   // 2
    GridCell(6, 4),   // 3
    GridCell(6, 5),   // 4
    GridCell(5, 6),   // 5
    GridCell(4, 6),   // 6
    GridCell(3, 6),   // 7
    GridCell(2, 6),   // 8 [Star]
    GridCell(1, 6),   // 9
    GridCell(0, 6),   // 10
    GridCell(0, 7),   // 11
    GridCell(0, 8),   // 12
    GridCell(1, 8),   // 13 [Green Start - Star]
    GridCell(2, 8),   // 14
    GridCell(3, 8),   // 15
    GridCell(4, 8),   // 16
    GridCell(5, 8),   // 17
    GridCell(6, 9),   // 18
    GridCell(6, 10),  // 19
    GridCell(6, 11),  // 20
    GridCell(6, 12),  // 21 [Star]
    GridCell(6, 13),  // 22
    GridCell(6, 14),  // 23
    GridCell(7, 14),  // 24
    GridCell(8, 14),  // 25
    GridCell(8, 13),  // 26 [Yellow Start - Star]
    GridCell(8, 12),  // 27
    GridCell(8, 11),  // 28
    GridCell(8, 10),  // 29
    GridCell(8, 9),   // 30
    GridCell(9, 8),   // 31
    GridCell(10, 8),  // 32
    GridCell(11, 8),  // 33
    GridCell(12, 8),  // 34 [Star]
    GridCell(13, 8),  // 35
    GridCell(14, 8),  // 36
    GridCell(14, 7),  // 37
    GridCell(14, 6),  // 38
    GridCell(13, 6),  // 39 [Blue Start - Star]
    GridCell(12, 6),  // 40
    GridCell(11, 6),  // 41
    GridCell(10, 6),  // 42
    GridCell(9, 6),   // 43
    GridCell(8, 5),   // 44
    GridCell(8, 4),   // 45
    GridCell(8, 3),   // 46
    GridCell(8, 2),   // 47 [Star]
    GridCell(8, 1),   // 48
    GridCell(8, 0),   // 49
    GridCell(7, 0),   // 50
    GridCell(6, 0),   // 51
  ];

  // Home columns for each color (52..56)
  static const Map<PlayerColor, List<GridCell>> homeColumns = {
    PlayerColor.red: [
      GridCell(7, 1),
      GridCell(7, 2),
      GridCell(7, 3),
      GridCell(7, 4),
      GridCell(7, 5),
    ],
    PlayerColor.green: [
      GridCell(1, 7),
      GridCell(2, 7),
      GridCell(3, 7),
      GridCell(4, 7),
      GridCell(5, 7),
    ],
    PlayerColor.yellow: [
      GridCell(7, 13),
      GridCell(7, 12),
      GridCell(7, 11),
      GridCell(7, 10),
      GridCell(7, 9),
    ],
    PlayerColor.blue: [
      GridCell(13, 7),
      GridCell(12, 7),
      GridCell(11, 7),
      GridCell(10, 7),
      GridCell(9, 7),
    ],
  };

  // Base positions for 4 tokens in each quadrant
  static const Map<PlayerColor, List<GridCell>> basePositions = {
    PlayerColor.red: [
      GridCell(1.5, 1.5),
      GridCell(1.5, 3.5),
      GridCell(3.5, 1.5),
      GridCell(3.5, 3.5),
    ],
    PlayerColor.green: [
      GridCell(1.5, 10.5),
      GridCell(1.5, 12.5),
      GridCell(3.5, 10.5),
      GridCell(3.5, 12.5),
    ],
    PlayerColor.yellow: [
      GridCell(10.5, 10.5),
      GridCell(10.5, 12.5),
      GridCell(12.5, 10.5),
      GridCell(12.5, 12.5),
    ],
    PlayerColor.blue: [
      GridCell(10.5, 1.5),
      GridCell(10.5, 3.5),
      GridCell(12.5, 1.5),
      GridCell(12.5, 3.5),
    ],
  };

  // Get global main path index from color + step count (1..51)
  static int getGlobalPathIndex(PlayerColor color, int stepCount) {
    int startOffset = 0;
    switch (color) {
      case PlayerColor.red:
        startOffset = 0;
        break;
      case PlayerColor.green:
        startOffset = 13;
        break;
      case PlayerColor.yellow:
        startOffset = 26;
        break;
      case PlayerColor.blue:
        startOffset = 39;
        break;
    }
    return (startOffset + (stepCount - 1)) % mainPathLength;
  }

  // Pure grid cell lookup from Token state
  static GridCell getCellPosition(PlayerColor color, TokenState state, int stepCount, int tokenIndex) {
    if (state == TokenState.base) {
      return basePositions[color]![tokenIndex];
    }
    if (state == TokenState.finished) {
      // Finished center cell
      return const GridCell(7, 7);
    }
    if (state == TokenState.homeColumn) {
      int homeIdx = min(stepCount - 52, 4);
      return homeColumns[color]![homeIdx];
    }
    // TokenState.path
    int globalIdx = getGlobalPathIndex(color, stepCount);
    return mainPath[globalIdx];
  }

  static bool isSafeCell(int globalPathIndex) {
    return safePathIndices.contains(globalPathIndex);
  }
}
