enum PlayerColor {
  red,
  green,
  yellow,
  blue,
}

enum PlayerType {
  human,
  computer,
}

enum TokenState {
  base,
  path,
  homeColumn,
  finished,
}

enum GamePhase {
  waitingRoll,
  rolling,
  waitingMove,
  moving,
  gameOver,
}
