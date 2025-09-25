import 'dart:ui';

class Obstacle {
  double x;
  double y;
  double speed = 5.0;

  Obstacle({required this.x, required this.y});

  void update() {
    x -= speed;
  }

  Rect getCollisionRect() {
    return Rect.fromLTWH(x + 10, y + 310, 60, 40);
  }
}
