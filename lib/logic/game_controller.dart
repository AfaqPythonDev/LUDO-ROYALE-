import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/audio.dart';
import '../models/enums.dart';
import '../models/player.dart';
import '../models/token.dart';
import 'ai_player.dart';
import 'board_path.dart';
import 'game_rules.dart';

class GameController extends ChangeNotifier {
  final Random _random = Random();
  final AudioManager _audio = AudioManager();

  // State Variables
  List<PlayerModel> players = [];
  List<TokenModel> tokens = [];
  int currentTurnIndex = 0;
  int diceValue = 1;
  GamePhase phase = GamePhase.waitingRoll;
  int consecutiveSixes = 0;

  List<PlayerColor> rankings = [];
  String? toastMessage;
  TokenModel? animatingToken;
  GridCell? activeHopPosition;

  // Selected player setup options
  int selectedPlayerCount = 4;
  Map<PlayerColor, String> customNames = {
    PlayerColor.red: "Player 1",
    PlayerColor.green: "Player 2",
    PlayerColor.yellow: "Player 3",
    PlayerColor.blue: "Player 4",
  };
  Map<PlayerColor, PlayerType> playerTypes = {
    PlayerColor.red: PlayerType.human,
    PlayerColor.green: PlayerType.human,
    PlayerColor.yellow: PlayerType.human,
    PlayerColor.blue: PlayerType.human,
  };

  PlayerModel get currentPlayer => players[currentTurnIndex];
  bool get isCurrentPlayerAI => currentPlayer.isComputer;

  // Initialize a new game based on setup configuration
  void initGame() {
    players.clear();
    tokens.clear();
    rankings.clear();
    currentTurnIndex = 0;
    diceValue = 1;
    consecutiveSixes = 0;
    phase = GamePhase.waitingRoll;
    toastMessage = null;

    List<PlayerColor> activeColors = [];
    if (selectedPlayerCount == 2) {
      // 2 Players -> Red (top-left) & Yellow (bottom-right)
      activeColors = [PlayerColor.red, PlayerColor.yellow];
    } else if (selectedPlayerCount == 3) {
      // 3 Players -> Red, Green, Yellow
      activeColors = [PlayerColor.red, PlayerColor.green, PlayerColor.yellow];
    } else {
      // 4 Players -> All
      activeColors = [PlayerColor.red, PlayerColor.green, PlayerColor.yellow, PlayerColor.blue];
    }

    int tokenIdCounter = 0;
    for (final color in activeColors) {
      final p = PlayerModel(
        color: color,
        name: customNames[color] ?? AppTheme_defaultName(color),
        type: playerTypes[color] ?? PlayerType.human,
      );
      players.add(p);

      for (int i = 0; i < 4; i++) {
        tokens.add(TokenModel(
          id: tokenIdCounter++,
          playerColor: color,
          tokenIndex: i,
        ));
      }
    }

    notifyListeners();

    // If first player is computer, trigger AI turn after delay
    if (currentPlayer.isComputer) {
      _scheduleAITurn();
    }
  }

  static String AppTheme_defaultName(PlayerColor color) {
    switch (color) {
      case PlayerColor.red:
        return "Red";
      case PlayerColor.green:
        return "Green";
      case PlayerColor.yellow:
        return "Yellow";
      case PlayerColor.blue:
        return "Blue";
    }
  }

  // Roll the dice
  Future<void> rollDice() async {
    if (phase != GamePhase.waitingRoll) return;

    phase = GamePhase.rolling;
    notifyListeners();

    _audio.playDiceRoll();

    // 700ms roll animation effect with rapid random values
    for (int i = 0; i < 7; i++) {
      diceValue = _random.nextInt(6) + 1;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 100));
    }

    // Final result
    diceValue = _random.nextInt(6) + 1;
    notifyListeners();

    if (diceValue == 6) {
      consecutiveSixes++;
      if (consecutiveSixes == 3) {
        // 3 consecutive 6s -> turn forfeited
        showToast("Three 6s! Turn forfeited 😅");
        consecutiveSixes = 0;
        await Future.delayed(const Duration(milliseconds: 1000));
        _nextTurn();
        return;
      }
    } else {
      consecutiveSixes = 0;
    }

    // Calculate legal moves
    final legal = GameRules.getLegalMoves(
      player: currentPlayer,
      diceValue: diceValue,
      allTokens: tokens,
    );

    if (legal.isEmpty) {
      showToast("No legal moves!");
      await Future.delayed(const Duration(milliseconds: 900));
      if (diceValue == 6) {
        // Gets extra roll on 6
        phase = GamePhase.waitingRoll;
        notifyListeners();
        if (currentPlayer.isComputer) _scheduleAITurn();
      } else {
        _nextTurn();
      }
    } else if (legal.length == 1) {
      // Auto-move single legal option
      phase = GamePhase.waitingMove;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 500));
      await moveToken(legal.first);
    } else {
      // Multiple legal moves
      phase = GamePhase.waitingMove;
      notifyListeners();

      if (currentPlayer.isComputer) {
        await Future.delayed(const Duration(milliseconds: 600));
        final selected = AIPlayer.selectBestMove(
          player: currentPlayer,
          diceValue: diceValue,
          legalMoves: legal,
          allTokens: tokens,
        );
        await moveToken(selected);
      }
    }
  }

  // Move token cell-by-cell
  Future<void> moveToken(TokenModel token) async {
    if (phase != GamePhase.waitingMove) return;
    if (token.playerColor != currentPlayer.color) return;

    final legal = GameRules.getLegalMoves(
      player: currentPlayer,
      diceValue: diceValue,
      allTokens: tokens,
    );

    if (!legal.any((t) => t.id == token.id)) return;

    phase = GamePhase.moving;
    animatingToken = token;
    notifyListeners();

    int targetStep;
    if (token.isBase) {
      targetStep = 1;
      token.state = TokenState.path;
      token.stepCount = 1;
      token.pathIndex = BoardPath.getGlobalPathIndex(token.playerColor, 1);
      _audio.playTokenMove();
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 200));
    } else {
      // Cell-by-cell hop animation
      int stepsToMove = diceValue;
      while (stepsToMove > 0) {
        token.stepCount++;
        if (token.stepCount > 51 && token.stepCount < 56) {
          token.state = TokenState.homeColumn;
        } else if (token.stepCount == 56) {
          token.state = TokenState.finished;
        } else if (token.stepCount <= 51) {
          token.state = TokenState.path;
          token.pathIndex = BoardPath.getGlobalPathIndex(token.playerColor, token.stepCount);
        }
        _audio.playTokenMove();
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 120));
        stepsToMove--;
      }
    }

    animatingToken = null;

    // Check captured token
    bool didCapture = false;
    if (token.isPath) {
      final captured = GameRules.getCapturedToken(
        movingToken: token,
        targetStepCount: token.stepCount,
        allTokens: tokens,
      );
      if (captured != null) {
        didCapture = true;
        _audio.playCapture();
        captured.resetToBase();
        showToast("${captured.playerColor.name.toUpperCase()} token captured!");
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 400));
      }
    }

    // Check if token reached home
    bool didReachHome = false;
    if (token.isFinished) {
      didReachHome = true;
      _audio.playTokenHome();
      showToast("Token Home! 🎉");
      notifyListeners();
    }

    // Check win condition
    if (GameRules.hasPlayerWon(currentPlayer.color, tokens)) {
      if (!rankings.contains(currentPlayer.color)) {
        rankings.add(currentPlayer.color);
        currentPlayer.rank = rankings.length;
      }

      // Check if game is over (only 1 player remains)
      int activeRemaining = players.where((p) => !p.isFinished).length;
      if (activeRemaining <= 1) {
        // Automatically rank last player
        for (final p in players) {
          if (!p.isFinished) {
            rankings.add(p.color);
            p.rank = rankings.length;
          }
        }
        phase = GamePhase.gameOver;
        _audio.playWin();
        notifyListeners();
        return;
      }
    }

    // Extra roll rule: 6 rolled, captured token, or token reached home
    bool extraRoll = (diceValue == 6) || didCapture || didReachHome;

    if (extraRoll && !currentPlayer.isFinished) {
      phase = GamePhase.waitingRoll;
      notifyListeners();
      if (currentPlayer.isComputer) {
        _scheduleAITurn();
      }
    } else {
      _nextTurn();
    }
  }

  void _nextTurn() {
    consecutiveSixes = 0;

    // Find next non-finished player
    int attempts = 0;
    do {
      currentTurnIndex = (currentTurnIndex + 1) % players.length;
      attempts++;
    } while (currentPlayer.isFinished && attempts < players.length);

    phase = GamePhase.waitingRoll;
    notifyListeners();

    if (currentPlayer.isComputer && phase != GamePhase.gameOver) {
      _scheduleAITurn();
    }
  }

  void _scheduleAITurn() {
    Timer(const Duration(milliseconds: 700), () {
      if (phase == GamePhase.waitingRoll && currentPlayer.isComputer) {
        rollDice();
      }
    });
  }

  void showToast(String msg) {
    toastMessage = msg;
    notifyListeners();
    Timer(const Duration(milliseconds: 1500), () {
      if (toastMessage == msg) {
        toastMessage = null;
        notifyListeners();
      }
    });
  }
}
