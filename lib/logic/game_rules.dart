import '../models/enums.dart';
import '../models/player.dart';
import '../models/token.dart';
import 'board_path.dart';

class GameRules {
  /// Calculate all legal token moves for a given player and dice value
  static List<TokenModel> getLegalMoves({
    required PlayerModel player,
    required int diceValue,
    required List<TokenModel> allTokens,
  }) {
    final playerTokens = allTokens.where((t) => t.playerColor == player.color).toList();
    final List<TokenModel> legalTokens = [];

    for (final token in playerTokens) {
      if (token.isFinished) continue;

      if (token.isBase) {
        // Can only move out of base on a 6
        if (diceValue == 6) {
          legalTokens.add(token);
        }
      } else {
        // Token is on main path or home column
        int newStepCount = token.stepCount + diceValue;
        if (newStepCount <= BoardPath.maxStepCount) {
          legalTokens.add(token);
        }
      }
    }

    return legalTokens;
  }

  /// Check if landing on a target path cell captures an opponent token.
  /// Returns the captured token if any, or null.
  static TokenModel? getCapturedToken({
    required TokenModel movingToken,
    required int targetStepCount,
    required List<TokenModel> allTokens,
  }) {
    // Cannot capture if moving into home column or base or finished
    if (targetStepCount > 51) return null;

    int targetGlobalPath = BoardPath.getGlobalPathIndex(movingToken.playerColor, targetStepCount);

    // Safe cells cannot be captured
    if (BoardPath.isSafeCell(targetGlobalPath)) {
      return null;
    }

    // Find opponents on target cell
    final opponentsOnCell = allTokens.where((t) {
      if (t.playerColor == movingToken.playerColor) return false;
      if (!t.isPath) return false;
      int opponentGlobal = BoardPath.getGlobalPathIndex(t.playerColor, t.stepCount);
      return opponentGlobal == targetGlobalPath;
    }).toList();

    // Landing on single opponent captures it
    if (opponentsOnCell.length == 1) {
      return opponentsOnCell.first;
    }

    return null;
  }

  /// Check if a player has won (all 4 tokens finished)
  static bool hasPlayerWon(PlayerColor color, List<TokenModel> allTokens) {
    final playerTokens = allTokens.where((t) => t.playerColor == color);
    return playerTokens.every((t) => t.isFinished);
  }
}
