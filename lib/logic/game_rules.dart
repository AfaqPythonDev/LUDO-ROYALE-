import '../models/enums.dart';
import '../models/game_rules_config.dart';
import '../models/player.dart';
import '../models/token.dart';
import 'board_path.dart';

class GameRules {
  /// Calculate all legal token moves for a given player and dice value
  static List<TokenModel> getLegalMoves({
    required PlayerModel player,
    required int diceValue,
    required List<TokenModel> allTokens,
    GameRulesConfig? config,
  }) {
    final rulesConfig = config ?? GameRulesConfig();
    final playerTokens = allTokens.where((t) => t.playerColor == player.color).toList();
    final List<TokenModel> legalTokens = [];

    for (final token in playerTokens) {
      if (token.isFinished) continue;

      if (token.isBase) {
        // Token can only leave base on a 6
        if (diceValue == 6) {
          // If blockades enabled, check if start cell has an opponent blockade
          if (rulesConfig.enableBlockades) {
            int startGlobal = BoardPath.getGlobalPathIndex(player.color, 1);
            if (isOpponentBlockade(
              movingColor: player.color,
              globalPathIndex: startGlobal,
              allTokens: allTokens,
            )) {
              // Blocked at start cell! Cannot leave base.
              continue;
            }
          }
          legalTokens.add(token);
        }
      } else {
        // Token is on main path or home column
        int targetStepCount = token.stepCount + diceValue;

        // Rule: Must roll exact number to finish (maxStepCount = 56)
        if (targetStepCount > BoardPath.maxStepCount) {
          continue;
        }

        // Rule: Blockades (Opponents cannot pass through or land on a block of 2+ tokens)
        if (rulesConfig.enableBlockades) {
          bool blocked = false;

          // Check intermediate steps and target step on main path (step 1 to 51)
          for (int s = token.stepCount + 1; s <= targetStepCount; s++) {
            if (s <= 51) {
              int gIndex = BoardPath.getGlobalPathIndex(player.color, s);
              if (isOpponentBlockade(
                movingColor: player.color,
                globalPathIndex: gIndex,
                allTokens: allTokens,
              )) {
                blocked = true;
                break;
              }
            }
          }

          if (blocked) {
            continue; // Move is illegal due to blockade
          }
        }

        legalTokens.add(token);
      }
    }

    return legalTokens;
  }

  /// Helper to check if a specific global path index contains an opponent blockade
  /// (2 or more tokens of the same opponent color).
  static bool isOpponentBlockade({
    required PlayerColor movingColor,
    required int globalPathIndex,
    required List<TokenModel> allTokens,
  }) {
    final Map<PlayerColor, int> opponentCounts = {};

    for (final t in allTokens) {
      if (t.playerColor == movingColor) continue;
      if (!t.isPath) continue;

      int tGlobal = BoardPath.getGlobalPathIndex(t.playerColor, t.stepCount);
      if (tGlobal == globalPathIndex) {
        opponentCounts[t.playerColor] = (opponentCounts[t.playerColor] ?? 0) + 1;
      }
    }

    return opponentCounts.values.any((count) => count >= 2);
  }

  /// Check if landing on a target path cell captures an opponent token.
  /// Returns the captured token if any, or null.
  static TokenModel? getCapturedToken({
    required TokenModel movingToken,
    required int targetStepCount,
    required List<TokenModel> allTokens,
    GameRulesConfig? config,
  }) {
    // Cannot capture if moving into home column (>51) or base or finished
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

    // Landing on single opponent captures it.
    // If blockades enabled, multiple tokens cannot be captured.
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
