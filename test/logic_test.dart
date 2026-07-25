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

  group('The Block (Doubling / Barrier) Rule - 14 Complete Test Cases', () {
    final playerRed = PlayerModel(color: PlayerColor.red, name: "Red");
    final playerBlue = PlayerModel(color: PlayerColor.blue, name: "Blue");
    final playerGreen = PlayerModel(color: PlayerColor.green, name: "Green");
    final config = GameRulesConfig(enableBlockades: true);

    test('1. Pass-through allowed by default (Leap over blockade)', () {
      // Red at step 11 (global path 10), Blue block at global path 13 (step 27 for Blue)
      final redToken = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 11);
      final blue1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 27); // (39+26)%52 = 13
      final blue2 = TokenModel(id: 5, playerColor: PlayerColor.blue, tokenIndex: 1, state: TokenState.path, stepCount: 27);

      // Default config (blockBlocksPassing = false): Red rolls 5 -> passes over 13 to land on 15 -> LEGAL!
      final moves = GameRules.getLegalMoves(player: playerRed, diceValue: 5, allTokens: [redToken, blue1, blue2], config: config);
      expect(moves, contains(redToken));

      final validation = GameRules.validateMove(token: redToken, diceValue: 5, allTokens: [redToken, blue1, blue2], config: config);
      expect(validation.isLegal, isTrue);

      // If blockBlocksPassing is explicitly enabled: Pass-through is rejected
      final passBlockedConfig = config.copyWith(blockBlocksPassing: true);
      final validationBlocked = GameRules.validateMove(token: redToken, diceValue: 5, allTokens: [redToken, blue1, blue2], config: passBlockedConfig);
      expect(validationBlocked.isLegal, isFalse);
      expect(validationBlocked.reason, equals(MoveReason.blockedPass));
    });

    test('2. Adjacent landing and passing over blockade', () {
      final redToken = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 11); // global 10
      final blue1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 27); // global 13
      final blue2 = TokenModel(id: 5, playerColor: PlayerColor.blue, tokenIndex: 1, state: TokenState.path, stepCount: 27);
      final allTokens = [redToken, blue1, blue2];

      // Roll 2 -> global 12 (legal)
      final v2 = GameRules.validateMove(token: redToken, diceValue: 2, allTokens: allTokens, config: config);
      expect(v2.isLegal, isTrue);

      // Roll 3 -> global 13 (illegal landing directly on top of opponent block)
      final v3 = GameRules.validateMove(token: redToken, diceValue: 3, allTokens: allTokens, config: config);
      expect(v3.isLegal, isFalse);
      expect(v3.reason, equals(MoveReason.blockedLand));

      // Roll 4 -> global 14 (legal passing over block at 13 to land on 14)
      final v4 = GameRules.validateMove(token: redToken, diceValue: 4, allTokens: allTokens, config: config);
      expect(v4.isLegal, isTrue);
    });

    test('3. Own block transparency', () {
      final redToken = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 11); // global 10
      final redBlock1 = TokenModel(id: 1, playerColor: PlayerColor.red, tokenIndex: 1, state: TokenState.path, stepCount: 14); // global 13
      final redBlock2 = TokenModel(id: 2, playerColor: PlayerColor.red, tokenIndex: 2, state: TokenState.path, stepCount: 14);

      final moves = GameRules.getLegalMoves(player: playerRed, diceValue: 5, allTokens: [redToken, redBlock1, redBlock2], config: config);
      expect(moves.length, equals(3)); // All red tokens are legal
    });

    test('4. Third token stacking', () {
      final red1 = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 14); // global 13
      final red2 = TokenModel(id: 1, playerColor: PlayerColor.red, tokenIndex: 1, state: TokenState.path, stepCount: 14);
      final red3 = TokenModel(id: 2, playerColor: PlayerColor.red, tokenIndex: 2, state: TokenState.path, stepCount: 11); // global 10

      final validation = GameRules.validateMove(token: red3, diceValue: 3, allTokens: [red1, red2, red3], config: config);
      expect(validation.isLegal, isTrue); // Can land 3rd token on own block
    });

    test('5. Dissolution', () {
      final redToken = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 11); // global 10
      final blue1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 27); // global 13
      final blue2MovedOut = TokenModel(id: 5, playerColor: PlayerColor.blue, tokenIndex: 1, state: TokenState.path, stepCount: 28); // global 14

      final moves = GameRules.getLegalMoves(player: playerRed, diceValue: 5, allTokens: [redToken, blue1, blue2MovedOut], config: config);
      expect(moves.contains(redToken), isTrue); // Dissolved! Only 1 Blue on 13.
    });

    test('6. Base entry blocked', () {
      final redBase = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.base, stepCount: 0);
      final blue1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 14); // (39+13)%52 = 0 (Red Start)
      final blue2 = TokenModel(id: 5, playerColor: PlayerColor.blue, tokenIndex: 1, state: TokenState.path, stepCount: 14);

      final moves = GameRules.getLegalMoves(player: playerRed, diceValue: 6, allTokens: [redBase, blue1, blue2], config: config);
      expect(moves.isEmpty, isTrue);
    });

    test('7. Mixed stack is not a block', () {
      final greenToken = TokenModel(id: 8, playerColor: PlayerColor.green, tokenIndex: 0, state: TokenState.path, stepCount: 10); // global 22
      final red1 = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 27); // global 26 (star)
      final blue1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 40); // global 26 (star)

      final validation = GameRules.validateMove(token: greenToken, diceValue: 5, allTokens: [greenToken, red1, blue1], config: config);
      expect(validation.isLegal, isTrue); // Mixed stack is not a block
    });

    test('7b. Opponent tokens overlapping on safe star cell can move out independently on next turn', () {
      // Red token and Blue token both on global path 26 (star cell)
      final redToken = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 27); // global 26
      final blueToken = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 40); // global 26
      final allTokens = [redToken, blueToken];

      // Red can move on any dice roll (1..6)
      for (int dice = 1; dice <= 6; dice++) {
        final redMoves = GameRules.getLegalMoves(player: playerRed, diceValue: dice, allTokens: allTokens, config: config);
        expect(redMoves, contains(redToken));
      }

      // Blue can move on any dice roll (1..6)
      for (int dice = 1; dice <= 6; dice++) {
        final blueMoves = GameRules.getLegalMoves(player: playerBlue, diceValue: dice, allTokens: allTokens, config: config);
        expect(blueMoves, contains(blueToken));
      }
    });

    test('8. Mixed stack becomes block', () {
      final greenToken = TokenModel(id: 8, playerColor: PlayerColor.green, tokenIndex: 0, state: TokenState.path, stepCount: 10); // global 22
      final red1 = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 27); // global 26 (star)
      final red2 = TokenModel(id: 1, playerColor: PlayerColor.red, tokenIndex: 1, state: TokenState.path, stepCount: 27); // global 26 (star)
      final blue1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 40); // global 26 (star)

      final allTokens = [greenToken, red1, red2, blue1];

      // Green is blocked by Red block on 26
      final greenValidation = GameRules.validateMove(token: greenToken, diceValue: 5, allTokens: allTokens, config: config);
      expect(greenValidation.isLegal, isFalse);

      // Blue token already sitting on 26 can leave normally
      final blueValidation = GameRules.validateMove(token: blue1, diceValue: 2, allTokens: allTokens, config: config);
      expect(blueValidation.isLegal, isTrue);
    });

    test('9. Lane stacking', () {
      final red1 = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.homeColumn, stepCount: 53);
      final red2 = TokenModel(id: 1, playerColor: PlayerColor.red, tokenIndex: 1, state: TokenState.homeColumn, stepCount: 53);
      final red3 = TokenModel(id: 2, playerColor: PlayerColor.red, tokenIndex: 2, state: TokenState.homeColumn, stepCount: 53);
      final red4 = TokenModel(id: 3, playerColor: PlayerColor.red, tokenIndex: 3, state: TokenState.homeColumn, stepCount: 52);

      final moves = GameRules.getLegalMoves(player: playerRed, diceValue: 2, allTokens: [red1, red2, red3, red4], config: config);
      expect(moves.contains(red4), isTrue); // No block effect in home lane!
    });

    test('10. Split move into lane', () {
      final redToken = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 50); // entrance is 51

      // Block on global path 50 (Red step 51 - entrance square)
      final blue1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 12); // (39+11)%52 = 50
      final blue2 = TokenModel(id: 5, playerColor: PlayerColor.blue, tokenIndex: 1, state: TokenState.path, stepCount: 12);

      // Roll 5 -> step 50+5=55. Step 51 is on track and blocked!
      final blockedRes = GameRules.validateMove(token: redToken, diceValue: 5, allTokens: [redToken, blue1, blue2], config: config);
      expect(blockedRes.isLegal, isFalse);

      // Place block on global path 51 (Green start - after entrance)
      final blueOn51_1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 13); // global 51
      final blueOn51_2 = TokenModel(id: 5, playerColor: PlayerColor.blue, tokenIndex: 1, state: TokenState.path, stepCount: 13);

      // Red moves from step 50 to 55 -> steps 51(track 50), 52(lane), 53(lane), 54(lane), 55(lane). Track 51 is never visited!
      final legalRes = GameRules.validateMove(token: redToken, diceValue: 5, allTokens: [redToken, blueOn51_1, blueOn51_2], config: config);
      expect(legalRes.isLegal, isTrue);
    });

    test('11. Immunity to capture', () {
      final yellowToken = TokenModel(id: 6, playerColor: PlayerColor.yellow, tokenIndex: 0, state: TokenState.path, stepCount: 36); // (26+35)%52 = 9
      final red1 = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 10); // global 9
      final red2 = TokenModel(id: 1, playerColor: PlayerColor.red, tokenIndex: 1, state: TokenState.path, stepCount: 10);

      final allTokens = [yellowToken, red1, red2];

      final validation = GameRules.validateMove(token: yellowToken, diceValue: 1, allTokens: allTokens, config: config);
      expect(validation.isLegal, isFalse); // Cannot land on 2-token block

      final captured = GameRules.getCapturedToken(movingToken: yellowToken, targetStepCount: 37, allTokens: allTokens, config: config);
      expect(captured, isNull); // Block is immune to capture!
    });

    test('12. Total lockout turn pass', () {
      // All 4 Red tokens blocked by opponent blocks
      final red1 = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.base, stepCount: 0);
      final red2 = TokenModel(id: 1, playerColor: PlayerColor.red, tokenIndex: 1, state: TokenState.base, stepCount: 0);
      final red3 = TokenModel(id: 2, playerColor: PlayerColor.red, tokenIndex: 2, state: TokenState.base, stepCount: 0);
      final red4 = TokenModel(id: 3, playerColor: PlayerColor.red, tokenIndex: 3, state: TokenState.base, stepCount: 0);

      // Blue block on Red's start cell 0
      final blue1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 14); // global 0
      final blue2 = TokenModel(id: 5, playerColor: PlayerColor.blue, tokenIndex: 1, state: TokenState.path, stepCount: 14);

      final moves = GameRules.getLegalMoves(player: playerRed, diceValue: 6, allTokens: [red1, red2, red3, red4, blue1, blue2], config: config);
      expect(moves.isEmpty, isTrue);
    });

    test('13. Anti-stalemate block breaking', () {
      final redBlock1 = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 11); // global 10
      final redBlock2 = TokenModel(id: 1, playerColor: PlayerColor.red, tokenIndex: 1, state: TokenState.path, stepCount: 11);
      final redOther = TokenModel(id: 2, playerColor: PlayerColor.red, tokenIndex: 2, state: TokenState.path, stepCount: 20);

      final Map<String, int> tracker = {
        "red_10": 8, // Sat on global 10 for 8 turns!
      };

      final moves = GameRules.getLegalMoves(
        player: playerRed,
        diceValue: 2,
        allTokens: [redBlock1, redBlock2, redOther],
        config: config,
        blockTurnTracker: tracker,
      );

      // Must force moving a token out of the stale block (redBlock1 or redBlock2)
      expect(moves.any((t) => t.id == redBlock1.id || t.id == redBlock2.id), isTrue);
      expect(moves.any((t) => t.id == redOther.id), isFalse);
    });

    test('14. Six breaks through block flag', () {
      final customConfig = GameRulesConfig(enableBlockades: true, sixBreaksThroughBlock: true);

      final redToken = TokenModel(id: 0, playerColor: PlayerColor.red, tokenIndex: 0, state: TokenState.path, stepCount: 10); // global 9
      final blue1 = TokenModel(id: 4, playerColor: PlayerColor.blue, tokenIndex: 0, state: TokenState.path, stepCount: 27); // global 13
      final blue2 = TokenModel(id: 5, playerColor: PlayerColor.blue, tokenIndex: 1, state: TokenState.path, stepCount: 27);

      final allTokens = [redToken, blue1, blue2];

      // Roll of 6 allows passing over global 13 to land on step 16 (global 15)
      final passRes = GameRules.validateMove(token: redToken, diceValue: 6, allTokens: allTokens, config: customConfig);
      expect(passRes.isLegal, isTrue);

      // Roll of 4 to land on 13 is still illegal
      final landRes = GameRules.validateMove(token: redToken, diceValue: 4, allTokens: allTokens, config: customConfig);
      expect(landRes.isLegal, isFalse);
      expect(landRes.reason, equals(MoveReason.blockedLand));
    });
  });
}
