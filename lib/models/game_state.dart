class GameState {
  int score = 0;
  int level = 1;
  double gameSpeed = 1.0;

  void reset() {
    score = 0;
    level = 1;
    gameSpeed = 1.0;
  }

  void updateDifficulty() {
    score++;

    // Increase level every 500 points
    level = (score ~/ 500) + 1;

    // Increase game speed with level
    gameSpeed = 1.0 + (level - 1) * 0.1;
  }
}
