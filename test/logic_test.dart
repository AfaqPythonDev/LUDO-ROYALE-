import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_royale/logic/ai_player.dart';
import 'package:ludo_royale/logic/board_path.dart';
import 'package:ludo_royale/logic/game_rules.dart';
import 'package:ludo_royale/models/enums.dart';
import 'package:ludo_royale/models/game_rules_config.dart';
import 'package:ludo_royale/models/player.dart';
import 'package:ludo_royale/models/token.dart';

void main() {
  group('Ludo Royale - Board Path & Coordinate Unit Tests', () {
    test('Main path length is exactly 52 cells', () {
      expect(BoardPath.mainPath.length, equals(52));
    });

    test('Safe star cell count is 8', () {
      expect(BoardPath.safePathIndices.length, equals(8));
      expect(BoardPath.safePathIndices, containsAll([0, 8, 13, 21, 26, 34, 39, 47]));
    });

    test('Color start path indices match specifications', () {
      final red = PlayerModel(color: PlayerColor.red, name: "Red");
      final green = PlayerModel(color: PlayerColor.green, name: "Green");
      final yellow = PlayerModel(color: PlayerColor.yellow, name: "Yellow");
      final blue = PlayerModel(color: PlayerColor.blue, name: "Blue");

      expect(red.startPathIndex, equals(0));
      expect(green.startPathIndex, equals(13));
      expect(yellow.startPathIndex, equals(26));
      expect(blue.startPathIndex, equals(39));
    });

    test('Global path index mapping handles wraparound correctly', () {
      // Red: step 1 -> index 0, step 51 -> index 50
      expect(BoardPath.getGlobalPathIndex(PlayerColor.red, 1), equals(0));
      expect(BoardPath.getGlobalPathIndex(PlayerColor.red, 51), equals(50));

      // Green: start at 13. step 1 -> index 13, step 40 -> index (13+39)%52 = 0
      expect(BoardPath.getGlobalPathIndex(PlayerColor.green, 1), equals(13));
      expect(BoardPath.getGlobalPathIndex(PlayerColor.green, 40), equals(0));

      // Yellow: start at 26. step 1 -> index 26
      expect(BoardPath.getGlobalPathIndex(PlayerColor.yellow, 1), equals(26));

      // Blue: start at 39. step 1 -> index 39
      expect(BoardPath.getGlobalPathIndex(PlayerColor.blue, 1), equals(39));
    });
  });

  group('Ludo Royale - Game Rules & Blockade Unit Tests', () {
    final playerRed = PlayerModel(color: PlayerColor.red, name: "Red");

    test('Tokens in base can ONLY move out on a 6', () {
      final tokenInBase = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0);

      for (int dice = 1; dice <= 5; dice++) {
        final moves = GameRules.getLegalMoves(
          player: playerRed,
          diceValue: dice,
          allTokens: [tokenInBase],
        );
        expect(moves.isEmpty, isTrue);
      }

      final movesOnSix = GameRules.getLegalMoves(
        player: playerRed,
        diceValue: 6,
        allTokens: [tokenInBase],
      );
      expect(movesOnSix.length, equals(1));
    });

    test('Blockade prevents opponents from passing or landing on it', () {
      // Red token at step 3 (global path 2)
      final redToken = TokenModel(
        id: 0,
        playerColor: PlayerColor.red,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 3,
      );

      // Yellow forms a blockade at global path 4 (2 yellow tokens)
      final yellowToken1 = TokenModel(
        id: 4,
        playerColor: PlayerColor.yellow,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 31, // (26 + 30)%52 = 4
      );
      final yellowToken2 = TokenModel(
        id: 5,
        playerColor: PlayerColor.yellow,
        tokenIndex: 1,
        state: TokenState.path,
        stepCount: 31, // global path 4
      );

      final allTokens = [redToken, yellowToken1, yellowToken2];

      // Red rolls 2 -> tries to land on step 5 (global path 4 - Blockade!). Should be illegal.
      final movesLandOnBlock = GameRules.getLegalMoves(
        player: playerRed,
        diceValue: 2,
        allTokens: allTokens,
        config: GameRulesConfig(enableBlockades: true),
      );
      expect(movesLandOnBlock.isEmpty, isTrue);

      // Red rolls 3 -> tries to pass through step 5 to reach step 6 (global path 5). Should be illegal!
      final movesPassThroughBlock = GameRules.getLegalMoves(
        player: playerRed,
        diceValue: 3,
        allTokens: allTokens,
        config: GameRulesConfig(enableBlockades: true),
      );
      expect(movesPassThroughBlock.isEmpty, isTrue);
    });

    test('Overstepping final home cell (stepCount > 56) is illegal', () {
      final tokenNearHome = TokenModel(
        id: 0,
        playerColor: PlayerColor.red,
        tokenIndex: 0,
        state: TokenState.homeColumn,
        stepCount: 54,
      );

      final movesFor3 = GameRules.getLegalMoves(
        player: playerRed,
        diceValue: 3, // 54 + 3 = 57 > 56 -> Overstep!
        allTokens: [tokenNearHome],
      );
      expect(movesFor3.isEmpty, isTrue);

      final movesFor2 = GameRules.getLegalMoves(
        player: playerRed,
        diceValue: 2, // 54 + 2 = 56 -> Exact!
        allTokens: [tokenNearHome],
      );
      expect(movesFor2.length, equals(1));
    });

    test('Capture opponent token on non-safe cell', () {
      final redToken = TokenModel(
        id: 0,
        playerColor: PlayerColor.red,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 9,
      );

      final yellowToken = TokenModel(
        id: 4,
        playerColor: PlayerColor.yellow,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 36, // (26 + 35)%52 = 9
      );

      final captured = GameRules.getCapturedToken(
        movingToken: redToken,
        targetStepCount: 10,
        allTokens: [redToken, yellowToken],
      );

      expect(captured, isNotNull);
      expect(captured?.playerColor, equals(PlayerColor.yellow));
    });

    test('Safe star cell grants capture immunity', () {
      final redToken = TokenModel(
        id: 0,
        playerColor: PlayerColor.red,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 8,
      );

      final yellowToken = TokenModel(
        id: 4,
        playerColor: PlayerColor.yellow,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 35, // (26 + 34)%52 = 8
      );

      final captured = GameRules.getCapturedToken(
        movingToken: redToken,
        targetStepCount: 9, // Target global path = 8 (Safe)
        allTokens: [redToken, yellowToken],
      );

      expect(captured, isNull);
    });
  });

  group('Ludo Royale - Computer AI Logic Unit Tests', () {
    final playerRed = PlayerModel(
      color: PlayerColor.red,
      name: "Red Bot",
      type: PlayerType.computer,
    );

    test('AI prioritizes capture over other moves', () {
      final token1 = TokenModel(
        id: 0,
        playerColor: PlayerColor.red,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 4,
      );

      final token2CanCapture = TokenModel(
        id: 1,
        playerColor: PlayerColor.red,
        tokenIndex: 1,
        state: TokenState.path,
        stepCount: 8,
      );

      final opponent = TokenModel(
        id: 4,
        playerColor: PlayerColor.yellow,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 36, // global index 9
      );

      final legal = [token1, token2CanCapture];

      final selected = AIPlayer.selectBestMove(
        player: playerRed,
        diceValue: 1,
        legalMoves: legal,
        allTokens: [token1, token2CanCapture, opponent],
      );

      expect(selected.id, equals(token2CanCapture.id));
    });
  });
}
