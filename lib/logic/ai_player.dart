import '../models/player.dart';
import '../models/token.dart';
import 'board_path.dart';
import 'game_rules.dart';

class AIPlayer {
  /// Select best token to move for AI based on priority heuristic:
  /// 1. Capture opponent token
  /// 2. Move token into final home cell (stepCount == 56)
  /// 3. Leave base on 6
  /// 4. Move token closest to home (highest stepCount)
  /// 5. First legal candidate
  static TokenModel selectBestMove({
    required PlayerModel player,
    required int diceValue,
    required List<TokenModel> legalMoves,
    required List<TokenModel> allTokens,
  }) {
    if (legalMoves.isEmpty) {
      throw Exception("No legal moves available for AI");
    }
    if (legalMoves.length == 1) {
      return legalMoves.first;
    }

    // Priority 1: Capture an opponent
    for (final token in legalMoves) {
      int targetStep = token.isBase ? 1 : token.stepCount + diceValue;
      if (targetStep <= 51) {
        final captured = GameRules.getCapturedToken(
          movingToken: token,
          targetStepCount: targetStep,
          allTokens: allTokens,
        );
        if (captured != null) {
          return token;
        }
      }
    }

    // Priority 2: Move token into final home cell (stepCount 56)
    for (final token in legalMoves) {
      if (!token.isBase && token.stepCount + diceValue == BoardPath.maxStepCount) {
        return token;
      }
    }

    // Priority 3: Leave base on 6
    if (diceValue == 6) {
      final baseToken = legalMoves.cast<TokenModel?>().firstWhere(
        (t) => t?.isBase == true,
        orElse: () => null,
      );
      if (baseToken != null) {
        return baseToken;
      }
    }

    // Priority 4: Move token closest to home (highest stepCount)
    TokenModel bestCandidate = legalMoves.first;
    int highestStep = -1;

    for (final token in legalMoves) {
      if (!token.isBase && token.stepCount > highestStep) {
        highestStep = token.stepCount;
        bestCandidate = token;
      }
    }

    return bestCandidate;
  }
}
