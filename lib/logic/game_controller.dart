import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../core/audio.dart';
import '../models/enums.dart';
import '../models/game_rules_config.dart';
import '../models/player.dart';
import '../models/token.dart';
import 'ai_player.dart';
import 'board_path.dart';
import 'game_rules.dart';

class GameController extends ChangeNotifier {
  final Random _random = Random();
  final AudioManager _audio = AudioManager();

  // Rules Configuration
  GameRulesConfig rulesConfig = GameRulesConfig();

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
  TokenModel? lastMovedToken;

  // Anti-stalemate block turn tracking
  Map<String, int> blockTurnTracker = {};

  // Turn Timer state
  Timer? _turnTimer;
  int turnSecondsRemaining = 0;

  // Starting roll state
  Map<PlayerColor, int> startingRolls = {};
  int startingRollIndex = 0;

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

  @override
  void dispose() {
    _turnTimer?.cancel();
    super.dispose();
  }

  // Initialize a new game based on setup configuration
  void initGame() {
    _turnTimer?.cancel();
    players.clear();
    tokens.clear();
    rankings.clear();
    startingRolls.clear();
    blockTurnTracker.clear();
    currentTurnIndex = 0;
    startingRollIndex = 0;
    diceValue = 1;
    consecutiveSixes = 0;
    toastMessage = null;
    lastMovedToken = null;

    List<PlayerColor> activeColors = [];
    if (selectedPlayerCount == 2) {
      activeColors = [PlayerColor.red, PlayerColor.yellow];
    } else if (selectedPlayerCount == 3) {
      activeColors = [PlayerColor.red, PlayerColor.green, PlayerColor.yellow];
    } else {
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

    if (rulesConfig.highRollToStart) {
      phase = GamePhase.startingRoll;
      notifyListeners();
      if (players[startingRollIndex].isComputer) {
        _scheduleStartingRollAI();
      }
    } else {
      phase = GamePhase.waitingRoll;
      notifyListeners();
      _startTurnTimer();
      if (currentPlayer.isComputer) {
        _scheduleAITurn();
      }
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

  // High-Roll Starting Phase Execution
  Future<void> rollStartingDice() async {
    if (phase != GamePhase.startingRoll) return;

    final player = players[startingRollIndex];
    _audio.playDiceRoll();

    for (int i = 0; i < 5; i++) {
      diceValue = _random.nextInt(6) + 1;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 80));
    }

    diceValue = _random.nextInt(6) + 1;
    player.startingRollValue = diceValue;
    startingRolls[player.color] = diceValue;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 600));

    startingRollIndex++;
    if (startingRollIndex < players.length) {
      notifyListeners();
      if (players[startingRollIndex].isComputer) {
        _scheduleStartingRollAI();
      }
    } else {
      // Determine highest roller
      int highestRoll = -1;
      int winnerIndex = 0;
      for (int i = 0; i < players.length; i++) {
        final val = players[i].startingRollValue ?? 0;
        if (val > highestRoll) {
          highestRoll = val;
          winnerIndex = i;
        }
      }

      currentTurnIndex = winnerIndex;
      showToast("${currentPlayer.name} rolled $highestRoll & goes first! 🎲");
      await Future.delayed(const Duration(milliseconds: 1400));

      phase = GamePhase.waitingRoll;
      notifyListeners();
      _startTurnTimer();

      if (currentPlayer.isComputer) {
        _scheduleAITurn();
      }
    }
  }

  void _scheduleStartingRollAI() {
    Timer(const Duration(milliseconds: 600), () {
      if (phase == GamePhase.startingRoll) {
        rollStartingDice();
      }
    });
  }

  // Turn Timer Management
  void _startTurnTimer() {
    _turnTimer?.cancel();
    if (rulesConfig.turnTimeLimitSeconds <= 0 || currentPlayer.isComputer || phase == GamePhase.gameOver) {
      turnSecondsRemaining = 0;
      return;
    }

    turnSecondsRemaining = rulesConfig.turnTimeLimitSeconds;
    notifyListeners();

    _turnTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (turnSecondsRemaining > 0) {
        turnSecondsRemaining--;
        notifyListeners();
      } else {
        _turnTimer?.cancel();
        _handleTurnTimeout();
      }
    });
  }

  void _resetTurnTimer() {
    _turnTimer?.cancel();
    turnSecondsRemaining = 0;
  }

  Future<void> _handleTurnTimeout() async {
    showToast("Time's up! Turn passed ⏱️");
    _audio.playDiceRoll();

    if (phase == GamePhase.waitingRoll) {
      await Future.delayed(const Duration(milliseconds: 600));
      _nextTurn();
    } else if (phase == GamePhase.waitingMove) {
      final legal = GameRules.getLegalMoves(
        player: currentPlayer,
        diceValue: diceValue,
        allTokens: tokens,
        config: rulesConfig,
      );
      if (legal.isNotEmpty) {
        await moveToken(legal.first);
      } else {
        _nextTurn();
      }
    }
  }

  // Roll the dice
  Future<void> rollDice() async {
    if (phase != GamePhase.waitingRoll) return;

    _resetTurnTimer();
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
        // 3 consecutive 6s -> forfeit or send last token to base based on config
        if (rulesConfig.threeSixesMode == ThreeSixesMode.returnLastTokenToBase && lastMovedToken != null && lastMovedToken!.playerColor == currentPlayer.color && !lastMovedToken!.isBase && !lastMovedToken!.isFinished) {
          lastMovedToken!.resetToBase();
          showToast("Three 6s! Token sent back to base 😅");
        } else {
          showToast("Three 6s! Turn forfeited 😅");
        }
        consecutiveSixes = 0;
        await Future.delayed(const Duration(milliseconds: 1000));
        _nextTurn();
        return;
      }
    } else {
      consecutiveSixes = 0;
    }

    // Calculate legal moves using GameRules with blockades configuration
    final legal = GameRules.getLegalMoves(
      player: currentPlayer,
      diceValue: diceValue,
      allTokens: tokens,
      config: rulesConfig,
      blockTurnTracker: blockTurnTracker,
    );

    if (legal.isEmpty) {
      showToast("No legal moves!");
      await Future.delayed(const Duration(milliseconds: 900));
      if (diceValue == 6) {
        // Extra roll on 6
        phase = GamePhase.waitingRoll;
        notifyListeners();
        _startTurnTimer();
        if (currentPlayer.isComputer) _scheduleAITurn();
      } else {
        _nextTurn();
      }
    } else if (legal.length == 1) {
      // Auto-move single legal option
      phase = GamePhase.waitingMove;
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 400));
      await moveToken(legal.first);
    } else {
      // Multiple legal moves available
      phase = GamePhase.waitingMove;
      notifyListeners();
      _startTurnTimer();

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
      config: rulesConfig,
      blockTurnTracker: blockTurnTracker,
    );

    if (!legal.any((t) => t.id == token.id)) return;

    _resetTurnTimer();
    phase = GamePhase.moving;
    animatingToken = token;
    lastMovedToken = token;
    notifyListeners();

    int targetStep;
    if (token.isBase) {
      targetStep = 1;
      token.state = TokenState.path;
      token.stepCount = 1;
      token.pathIndex = BoardPath.getGlobalPathIndex(token.playerColor, 1);
      if (rulesConfig.enableScoring) currentPlayer.score += 1;
      _audio.playTokenMove();
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 200));
    } else {
      // Cell-by-cell hop animation
      int stepsToMove = diceValue;
      while (stepsToMove > 0) {
        token.stepCount++;
        if (rulesConfig.enableScoring) currentPlayer.score += 1;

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
        config: rulesConfig,
      );
      if (captured != null) {
        didCapture = true;
        _audio.playCapture();
        captured.resetToBase();
        if (rulesConfig.enableScoring) currentPlayer.score += 50; // Capture bonus points
        showToast("${captured.playerColor.name.toUpperCase()} token captured! +50 pts");
        notifyListeners();
        await Future.delayed(const Duration(milliseconds: 400));
      }
    }

    // Check if token reached home
    bool didReachHome = false;
    if (token.isFinished) {
      didReachHome = true;
      _audio.playTokenHome();
      if (rulesConfig.enableScoring) currentPlayer.score += 100; // Finish bonus points
      showToast("Token Home! 🎉 +100 pts");
      notifyListeners();
    }

    // Check win condition
    if (GameRules.hasPlayerWon(currentPlayer.color, tokens)) {
      if (!rankings.contains(currentPlayer.color)) {
        rankings.add(currentPlayer.color);
        currentPlayer.rank = rankings.length;
      }

      int activeRemaining = players.where((p) => !p.isFinished).length;
      if (activeRemaining <= 1) {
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
      _startTurnTimer();
      if (currentPlayer.isComputer) {
        _scheduleAITurn();
      }
    } else {
      _nextTurn();
    }
  }

  void _nextTurn() {
    _resetTurnTimer();
    consecutiveSixes = 0;

    _updateBlockTurnTracker();

    int attempts = 0;
    do {
      currentTurnIndex = (currentTurnIndex + 1) % players.length;
      attempts++;
    } while (currentPlayer.isFinished && attempts < players.length);

    phase = GamePhase.waitingRoll;
    notifyListeners();
    _startTurnTimer();

    if (currentPlayer.isComputer && phase != GamePhase.gameOver) {
      _scheduleAITurn();
    }
  }

  void _updateBlockTurnTracker() {
    if (!rulesConfig.enableBlockades) return;

    final Map<String, int> currentBlockCounts = {};
    for (final t in tokens) {
      if (t.isPath) {
        int gIndex = BoardPath.getGlobalPathIndex(t.playerColor, t.stepCount);
        String key = "${t.playerColor.name}_$gIndex";
        currentBlockCounts[key] = (currentBlockCounts[key] ?? 0) + 1;
      }
    }

    final Set<String> activeBlockKeys = {};
    currentBlockCounts.forEach((key, count) {
      if (count >= rulesConfig.blockMinTokens) {
        activeBlockKeys.add(key);
        blockTurnTracker[key] = (blockTurnTracker[key] ?? 0) + 1;
      }
    });

    blockTurnTracker.removeWhere((key, _) => !activeBlockKeys.contains(key));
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
