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
  bool highRollToStart;
  int turnTimeLimitSeconds; // 0 = Off, 15, 30
  ThreeSixesMode threeSixesMode;
  CaptureBonusMode captureBonusMode;
  bool enableScoring;
  bool enableColorblindSymbols;

  GameRulesConfig({
    this.enableBlockades = true,
    this.highRollToStart = false,
    this.turnTimeLimitSeconds = 0,
    this.threeSixesMode = ThreeSixesMode.forfeitTurn,
    this.captureBonusMode = CaptureBonusMode.extraRoll,
    this.enableScoring = true,
    this.enableColorblindSymbols = true,
  });

  GameRulesConfig copyWith({
    bool? enableBlockades,
    bool? highRollToStart,
    int? turnTimeLimitSeconds,
    ThreeSixesMode? threeSixesMode,
    CaptureBonusMode? captureBonusMode,
    bool? enableScoring,
    bool? enableColorblindSymbols,
  }) {
    return GameRulesConfig(
      enableBlockades: enableBlockades ?? this.enableBlockades,
      highRollToStart: highRollToStart ?? this.highRollToStart,
      turnTimeLimitSeconds: turnTimeLimitSeconds ?? this.turnTimeLimitSeconds,
      threeSixesMode: threeSixesMode ?? this.threeSixesMode,
      captureBonusMode: captureBonusMode ?? this.captureBonusMode,
      enableScoring: enableScoring ?? this.enableScoring,
      enableColorblindSymbols: enableColorblindSymbols ?? this.enableColorblindSymbols,
    );
  }
}
