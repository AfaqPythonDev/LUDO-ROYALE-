import 'enums.dart';

class TokenModel {
  final int id;
  final PlayerColor playerColor;
  final int tokenIndex; // 0, 1, 2, 3

  TokenState state;
  int stepCount; // 0 = base; 1..51 = main path; 52..56 = home column & home
  int pathIndex; // global main path index (0..51), only valid when state == TokenState.path

  TokenModel({
    required this.id,
    required this.playerColor,
    required this.tokenIndex,
    this.state = TokenState.base,
    this.stepCount = 0,
    this.pathIndex = 0,
  });

  bool get isBase => state == TokenState.base;
  bool get isPath => state == TokenState.path;
  bool get isHomeColumn => state == TokenState.homeColumn;
  bool get isFinished => state == TokenState.finished;

  TokenModel copyWith({
    TokenState? state,
    int? stepCount,
    int? pathIndex,
  }) {
    return TokenModel(
      id: id,
      playerColor: playerColor,
      tokenIndex: tokenIndex,
      state: state ?? this.state,
      stepCount: stepCount ?? this.stepCount,
      pathIndex: pathIndex ?? this.pathIndex,
    );
  }

  void resetToBase() {
    state = TokenState.base;
    stepCount = 0;
    pathIndex = 0;
  }
}
