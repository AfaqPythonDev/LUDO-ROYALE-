import '../models/enums.dart';
import '../models/game_rules_config.dart';
import '../models/player.dart';
import '../models/token.dart';
import 'board_path.dart';

enum BlockType {
  none,
  soft,
  hard,
}

enum MoveReason {
  legal,
  blockedPass,
  blockedLand,
  noExactCount,
  needSixToEnter,
  invalidTokenState,
}

class MoveValidationResult {
  final bool isLegal;
  final MoveReason reason;
  final String description;

  const MoveValidationResult({
    required this.isLegal,
    required this.reason,
    required this.description,
  });

  static const legal = MoveValidationResult(
    isLegal: true,
    reason: MoveReason.legal,
    description: "Legal move",
  );
}

class GameRules {
  /// Evaluates if a given global main-track index contains an opponent block.
  /// Block rule ONLY reads TRACK(i) squares. BASE, LANE, and HOME are exempt.
  static BlockType isBlockedSquare({
    required int globalPathIndex,
    required PlayerColor movingColor,
    required List<TokenModel> allTokens,
    required GameRulesConfig config,
  }) {
    if (!config.enableBlockades) return BlockType.none;

    final Map<PlayerColor, int> opponentCounts = {};

    for (final t in allTokens) {
      if (t.playerColor == movingColor) continue; // Own tokens never form an opponent block
      if (!t.isPath) continue; // Only TRACK(i) tokens count towards blocks

      int tGlobal = BoardPath.getGlobalPathIndex(t.playerColor, t.stepCount);
      if (tGlobal == globalPathIndex) {
        opponentCounts[t.playerColor] = (opponentCounts[t.playerColor] ?? 0) + 1;
      }
    }

    for (final entry in opponentCounts.entries) {
      if (entry.value >= config.blockMinTokens) {
        // Block detected for this opponent colour!
        bool isSafe = BoardPath.isSafeCell(globalPathIndex);

        // Check if this square is an opponent's start square
        bool isOpponentStart = false;
        for (final color in PlayerColor.values) {
          if (color != movingColor && BoardPath.getGlobalPathIndex(color, 1) == globalPathIndex) {
            isOpponentStart = true;
            break;
          }
        }

        if (isSafe && !config.blocksAllowedOnSafeSquares) {
          continue;
        }

        if (isOpponentStart && !config.blocksAllowedOnOpponentStart) {
          continue;
        }

        if (isSafe && config.safeSquareBlocksAreSoft) {
          return BlockType.soft;
        }

        return BlockType.hard;
      }
    }

    return BlockType.none;
  }

  /// Helper for backwards compatibility
  static bool isOpponentBlockade({
    required PlayerColor movingColor,
    required int globalPathIndex,
    required List<TokenModel> allTokens,
    GameRulesConfig? config,
  }) {
    final rulesConfig = config ?? GameRulesConfig();
    return isBlockedSquare(
      globalPathIndex: globalPathIndex,
      movingColor: movingColor,
      allTokens: allTokens,
      config: rulesConfig,
    ) == BlockType.hard;
  }

  /// Validate a token move according to the full Block specification.
  static MoveValidationResult validateMove({
    required TokenModel token,
    required int diceValue,
    required List<TokenModel> allTokens,
    required GameRulesConfig config,
  }) {
    if (token.isFinished) {
      return const MoveValidationResult(
        isLegal: false,
        reason: MoveReason.invalidTokenState,
        description: "Token has already finished",
      );
    }

    if (token.isBase) {
      if (diceValue != 6) {
        return const MoveValidationResult(
          isLegal: false,
          reason: MoveReason.needSixToEnter,
          description: "Requires a 6 to enter from base",
        );
      }

      int startGlobal = BoardPath.getGlobalPathIndex(token.playerColor, 1);
      BlockType block = isBlockedSquare(
        globalPathIndex: startGlobal,
        movingColor: token.playerColor,
        allTokens: allTokens,
        config: config,
      );

      if (config.blockBlocksLanding && (block == BlockType.hard || block == BlockType.soft)) {
        return const MoveValidationResult(
          isLegal: false,
          reason: MoveReason.blockedLand,
          description: "Start square holds an opponent block",
        );
      }

      return MoveValidationResult.legal;
    }

    // Token is on main track or home column
    int targetStepCount = token.stepCount + diceValue;
    if (targetStepCount > BoardPath.maxStepCount) {
      return const MoveValidationResult(
        isLegal: false,
        reason: MoveReason.noExactCount,
        description: "Overshoots home triangle",
      );
    }

    int currentStep = token.stepCount;

    // 1. Passage Check (p1 .. p(n-1))
    if (config.blockBlocksPassing && !(config.sixBreaksThroughBlock && diceValue == 6)) {
      for (int s = currentStep + 1; s < targetStepCount; s++) {
        if (s <= 51) {
          int gIndex = BoardPath.getGlobalPathIndex(token.playerColor, s);
          BlockType b = isBlockedSquare(
            globalPathIndex: gIndex,
            movingColor: token.playerColor,
            allTokens: allTokens,
            config: config,
          );
          if (b == BlockType.hard) {
            return const MoveValidationResult(
              isLegal: false,
              reason: MoveReason.blockedPass,
              description: "Path passes through an opponent block",
            );
          }
        }
        // s > 51 (Home Column/Lane) is never blocked!
      }
    }

    // 2. Landing Check (pn)
    if (targetStepCount <= 51 && config.blockBlocksLanding) {
      int destGlobal = BoardPath.getGlobalPathIndex(token.playerColor, targetStepCount);
      BlockType b = isBlockedSquare(
        globalPathIndex: destGlobal,
        movingColor: token.playerColor,
        allTokens: allTokens,
        config: config,
      );
      if (b == BlockType.hard || b == BlockType.soft) {
        return const MoveValidationResult(
          isLegal: false,
          reason: MoveReason.blockedLand,
          description: "Destination square holds an opponent block",
        );
      }
    }

    return MoveValidationResult.legal;
  }

  /// Calculate all legal token moves for a given player and dice value
  static List<TokenModel> getLegalMoves({
    required PlayerModel player,
    required int diceValue,
    required List<TokenModel> allTokens,
    GameRulesConfig? config,
    Map<String, int>? blockTurnTracker,
  }) {
    final rulesConfig = config ?? GameRulesConfig();
    final playerTokens = allTokens.where((t) => t.playerColor == player.color).toList();

    // Check for stale blocks owned by this player
    List<TokenModel> staleBlockTokens = [];
    if (blockTurnTracker != null && rulesConfig.maxConsecutiveTurnsOnOneSquare > 0) {
      final Map<int, List<TokenModel>> ownTrackStacks = {};
      for (final t in playerTokens) {
        if (t.isPath) {
          int gIndex = BoardPath.getGlobalPathIndex(t.playerColor, t.stepCount);
          ownTrackStacks.putIfAbsent(gIndex, () => []).add(t);
        }
      }

      for (final entry in ownTrackStacks.entries) {
        int gIndex = entry.key;
        List<TokenModel> stack = entry.value;
        if (stack.length >= rulesConfig.blockMinTokens) {
          String key = "${player.color.name}_$gIndex";
          int turns = blockTurnTracker[key] ?? 0;
          if (turns >= rulesConfig.maxConsecutiveTurnsOnOneSquare) {
            staleBlockTokens.addAll(stack);
          }
        }
      }
    }

    final List<TokenModel> validTokens = [];
    for (final token in playerTokens) {
      final res = validateMove(
        token: token,
        diceValue: diceValue,
        allTokens: allTokens,
        config: rulesConfig,
      );
      if (res.isLegal) {
        validTokens.add(token);
      }
    }

    // Anti-stalemate enforcement: force moving out of a stale block if legal move exists for it
    if (staleBlockTokens.isNotEmpty) {
      final staleMovable = validTokens.where((t) => staleBlockTokens.any((st) => st.id == t.id)).toList();
      if (staleMovable.isNotEmpty) {
        return staleMovable;
      }
    }

    return validTokens;
  }

  /// Check if landing on a target path cell captures an opponent token.
  /// Returns the captured token if any, or null.
  static TokenModel? getCapturedToken({
    required TokenModel movingToken,
    required int targetStepCount,
    required List<TokenModel> allTokens,
    GameRulesConfig? config,
  }) {
    final rulesConfig = config ?? GameRulesConfig();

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

    // Immune to capture if 2+ tokens form a block
    if (rulesConfig.blockedTokensAreImmuneToCapture && opponentsOnCell.length >= rulesConfig.blockMinTokens) {
      return null;
    }

    // Landing on single opponent captures it.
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
