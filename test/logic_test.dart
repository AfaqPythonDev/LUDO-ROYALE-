import 'package:flutter_test/flutter_test.dart';
import 'package:ludo_royale/logic/ai_player.dart';
import 'package:ludo_royale/logic/board_path.dart';
import 'package:ludo_royale/logic/game_rules.dart';
import 'package:ludo_royale/models/enums.dart';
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

  group('Ludo Royale - Game Rules Unit Tests', () {
    final playerRed = PlayerModel(color: PlayerColor.red, name: "Red");
    final playerYellow = PlayerModel(color: PlayerColor.yellow, name: "Yellow");

    test('Tokens in base can ONLY move out on a 6', () {
      final tokenInBase = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0);

      // Roll 1..5 -> 0 legal moves
      for (int dice = 1; dice <= 5; dice++) {
        final moves = GameRules.getLegalMoves(
          player: playerRed,
          diceValue: dice,
          allTokens: [tokenInBase],
        );
        expect(moves.isEmpty, isTrue);
      }

      // Roll 6 -> 1 legal move out of base
      final movesOnSix = GameRules.getLegalMoves(
        player: playerRed,
        diceValue: 6,
        allTokens: [tokenInBase],
      );
      expect(movesOnSix.length, equals(1));
    });

    test('Overstepping final home cell (stepCount > 56) is illegal', () {
      // Token at step 54 in home column
      final tokenNearHome = TokenModel(
        id: 0,
        playerColor: PlayerColor.red,
        tokenIndex: 0,
        state: TokenState.homeColumn,
        stepCount: 54,
      );

      // Need exact roll of 2 to reach 56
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
      // Red token moving to step 10 -> global path 9 (non-safe cell)
      final redToken = TokenModel(
        id: 0,
        playerColor: PlayerColor.red,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 9,
      );

      // Yellow token on global path 9
      final yellowToken = TokenModel(
        id: 4,
        playerColor: PlayerColor.yellow,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 36, // (26 + 35)%52 = 9
      );

      final captured = GameRules.getCapturedToken(
        movingToken: redToken,
        targetStepCount: 10, // Moves to global path 9
        allTokens: [redToken, yellowToken],
      );

      expect(captured, isNotNull);
      expect(captured?.playerColor, equals(PlayerColor.yellow));
    });

    test('Safe star cell grants capture immunity', () {
      // Red token moving to global path 8 (Safe Star Cell #8)
      final redToken = TokenModel(
        id: 0,
        playerColor: PlayerColor.red,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 8,
      );

      // Yellow token standing on global path 8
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

      expect(captured, isNull); // Protected on safe cell!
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

      // Opponent at global index 9
      final opponent = TokenModel(
        id: 4,
        playerColor: PlayerColor.yellow,
        tokenIndex: 0,
        state: TokenState.path,
        stepCount: 36, // global index 9
      );

      // Dice roll = 1. token2CanCapture moves 8 -> 9 (capturing opponent!)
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
