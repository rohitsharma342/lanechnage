class GameConstants {
  static const int numberOfLanes = 3;
  static const double carSpeed = 200.0;
  static const double laneWidth = 120.0;
  static const double carWidth = 80.0;
  static const double carHeight = 60.0;
  static const int questionsPerGame = 10;
  static const int pointsPerCorrectAnswer = 10;
  static const Duration questionDisplayTime = Duration(seconds: 3);
  static const Duration gameOverDelay = Duration(milliseconds: 500);
  static const Duration laneChangeAnimation = Duration(milliseconds: 300);
}