import 'dart:ui';

class ParallaxLayer {
  double x;
  final String imagePath;
  final double scrollSpeed;

  ParallaxLayer({
    this.x = 0,
    required this.imagePath,
    required this.scrollSpeed,
  });

  void update(double baseSpeed) {
    x -= scrollSpeed * baseSpeed;
    if (x <= -1280) { // Reset when image width is passed
      x = 0;
    }
  }
}