import 'enums.dart';

class PlayerModel {
  final PlayerColor color;
  String name;
  PlayerType type;
  int? rank;
  int score;
  int? startingRollValue;

  PlayerModel({
    required this.color,
    required this.name,
    this.type = PlayerType.human,
    this.rank,
    this.score = 0,
    this.startingRollValue,
  });

  bool get isHuman => type == PlayerType.human;
  bool get isComputer => type == PlayerType.computer;
  bool get isFinished => rank != null;

  // Start index on the global 52-cell board path
  int get startPathIndex {
    switch (color) {
      case PlayerColor.red:
        return 0;
      case PlayerColor.green:
        return 13;
      case PlayerColor.yellow:
        return 26;
      case PlayerColor.blue:
        return 39;
    }
  }

  PlayerModel copyWith({
    String? name,
    PlayerType? type,
    int? rank,
    int? score,
    int? startingRollValue,
  }) {
    return PlayerModel(
      color: color,
      name: name ?? this.name,
      type: type ?? this.type,
      rank: rank ?? this.rank,
      score: score ?? this.score,
      startingRollValue: startingRollValue ?? this.startingRollValue,
    );
  }
}
