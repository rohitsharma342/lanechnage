enum GameStatus {
  initial,
  playing,
  gameOver,
  paused,
}

class GameState {
  final int currentQuestionIndex;
  final int score;
  final int carLane;
  final GameStatus status;
  final bool isAnswering;
  final int lives;

  const GameState({
    this.currentQuestionIndex = 0,
    this.score = 0,
    this.carLane = 1,
    this.status = GameStatus.initial,
    this.isAnswering = false,
    this.lives = 3,
  });

  GameState copyWith({
    int? currentQuestionIndex,
    int? score,
    int? carLane,
    GameStatus? status,
    bool? isAnswering,
    int? lives,
  }) {
    return GameState(
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      score: score ?? this.score,
      carLane: carLane ?? this.carLane,
      status: status ?? this.status,
      isAnswering: isAnswering ?? this.isAnswering,
      lives: lives ?? this.lives,
    );
  }
}