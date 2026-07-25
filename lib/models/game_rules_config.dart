enum ThreeSixesMode {
  forfeitTurn,
  returnLastTokenToBase,
}

enum CaptureBonusMode {
  extraRoll,
  plus20Squares,
  both,
}

class GameRulesConfig {
  bool enableBlockades;
  int blockMinTokens;
  bool blockBlocksLanding;
  bool blockBlocksPassing;
  bool blocksAllowedOnSafeSquares;
  bool safeSquareBlocksAreSoft;
  bool blocksAllowedOnOpponentStart;
  bool sixBreaksThroughBlock;
  bool blockedTokensAreImmuneToCapture;
  int maxConsecutiveTurnsOnOneSquare;

  bool highRollToStart;
  int turnTimeLimitSeconds; // 0 = Off, 15, 30
  ThreeSixesMode threeSixesMode;
  CaptureBonusMode captureBonusMode;
  bool enableScoring;
  bool enableColorblindSymbols;

  GameRulesConfig({
    this.enableBlockades = true,
    this.blockMinTokens = 2,
    this.blockBlocksLanding = true,
    this.blockBlocksPassing = false,
    this.blocksAllowedOnSafeSquares = true,
    this.safeSquareBlocksAreSoft = false,
    this.blocksAllowedOnOpponentStart = true,
    this.sixBreaksThroughBlock = false,
    this.blockedTokensAreImmuneToCapture = true,
    this.maxConsecutiveTurnsOnOneSquare = 8,
    this.highRollToStart = false,
    this.turnTimeLimitSeconds = 0,
    this.threeSixesMode = ThreeSixesMode.forfeitTurn,
    this.captureBonusMode = CaptureBonusMode.extraRoll,
    this.enableScoring = true,
    this.enableColorblindSymbols = true,
  });

  GameRulesConfig copyWith({
    bool? enableBlockades,
    int? blockMinTokens,
    bool? blockBlocksLanding,
    bool? blockBlocksPassing,
    bool? blocksAllowedOnSafeSquares,
    bool? safeSquareBlocksAreSoft,
    bool? blocksAllowedOnOpponentStart,
    bool? sixBreaksThroughBlock,
    bool? blockedTokensAreImmuneToCapture,
    int? maxConsecutiveTurnsOnOneSquare,
    bool? highRollToStart,
    int? turnTimeLimitSeconds,
    ThreeSixesMode? threeSixesMode,
    CaptureBonusMode? captureBonusMode,
    bool? enableScoring,
    bool? enableColorblindSymbols,
  }) {
    return GameRulesConfig(
      enableBlockades: enableBlockades ?? this.enableBlockades,
      blockMinTokens: blockMinTokens ?? this.blockMinTokens,
      blockBlocksLanding: blockBlocksLanding ?? this.blockBlocksLanding,
      blockBlocksPassing: blockBlocksPassing ?? this.blockBlocksPassing,
      blocksAllowedOnSafeSquares: blocksAllowedOnSafeSquares ?? this.blocksAllowedOnSafeSquares,
      safeSquareBlocksAreSoft: safeSquareBlocksAreSoft ?? this.safeSquareBlocksAreSoft,
      blocksAllowedOnOpponentStart: blocksAllowedOnOpponentStart ?? this.blocksAllowedOnOpponentStart,
      sixBreaksThroughBlock: sixBreaksThroughBlock ?? this.sixBreaksThroughBlock,
      blockedTokensAreImmuneToCapture: blockedTokensAreImmuneToCapture ?? this.blockedTokensAreImmuneToCapture,
      maxConsecutiveTurnsOnOneSquare: maxConsecutiveTurnsOnOneSquare ?? this.maxConsecutiveTurnsOnOneSquare,
      highRollToStart: highRollToStart ?? this.highRollToStart,
      turnTimeLimitSeconds: turnTimeLimitSeconds ?? this.turnTimeLimitSeconds,
      threeSixesMode: threeSixesMode ?? this.threeSixesMode,
      captureBonusMode: captureBonusMode ?? this.captureBonusMode,
      enableScoring: enableScoring ?? this.enableScoring,
      enableColorblindSymbols: enableColorblindSymbols ?? this.enableColorblindSymbols,
    );
  }
}
