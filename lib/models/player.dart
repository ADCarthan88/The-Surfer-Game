import 'dart:ui';

class Player {
  double x = 100;
  double y = 0;
  double rotation = 0;
  int currentLane = 0; // -1: left, 0: center, 1: right
  final String gender;

  Player(this.gender);

  void move(double dx) {
    x += dx;
    // Constrain player within screen bounds
    x = x.clamp(50.0, 300.0);
  }

  void changeLane(int direction) {
    if ((currentLane == -1 && direction < 0) ||
        (currentLane == 1 && direction > 0)) {
      return;
    }
    currentLane += direction;
    y = currentLane * 100.0;
  }

  void update() {
    // Add any animation or physics updates here
    rotation = (x - 100) * 0.01; // Tilt based on movement
  }

  bool checkCollision(dynamic obstacle) {
    final playerRect = _getCollisionRect();
    final obstacleRect = obstacle.getCollisionRect();
    return playerRect.overlaps(obstacleRect);
  }

  _getCollisionRect() {
    return Rect.fromLTWH(x + 10, y + 310, 40, 80);
  }
}
