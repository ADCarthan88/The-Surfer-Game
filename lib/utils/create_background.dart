import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  // Create a new image with the size 1280x720
  final image = img.Image(width: 1280, height: 720);

  // Fill with sky gradient
  for (int y = 0; y < image.height; y++) {
    // Calculate gradient color
    double t = y / image.height;
    int r = (135 * (1 - t) + 230 * t).round();
    int g = (206 * (1 - t) + 243 * t).round();
    int b = (235 * (1 - t) + 255 * t).round();

    // Draw horizontal line of the gradient
    for (int x = 0; x < image.width; x++) {
      image.setPixel(x, y, img.ColorRgba8(r, g, b, 255));
    }
  }

  // Draw mountains
  final mountainColor = img.ColorRgba8(47, 79, 79, 128);
  for (int x = 0; x < image.width; x += 100) {
    drawTriangle(
      image,
      x.toDouble(),
      image.height * 0.7,
      (x + 50).toDouble(),
      image.height * 0.5,
      (x + 100).toDouble(),
      image.height * 0.7,
      mountainColor,
    );
  }

  // Draw trees
  final treeColor = img.ColorRgba8(27, 77, 62, 77);
  for (int x = 20; x < image.width; x += 60) {
    drawTriangle(
      image,
      x.toDouble(),
      image.height * 0.7,
      (x - 20).toDouble(),
      image.height * 0.7 + 40,
      (x + 20).toDouble(),
      image.height * 0.7 + 40,
      treeColor,
    );
  }

  // Save the image
  File('assets/images/forest_back.png').writeAsBytesSync(img.encodePng(image));
}

void drawTriangle(
  img.Image image,
  double x1,
  double y1,
  double x2,
  double y2,
  double x3,
  double y3,
  img.Color color,
) {
  // Convert to integer coordinates
  int ix1 = x1.round(), iy1 = y1.round();
  int ix2 = x2.round(), iy2 = y2.round();
  int ix3 = x3.round(), iy3 = y3.round();

  // Calculate bounding box
  int minX = [ix1, ix2, ix3].reduce((a, b) => a < b ? a : b);
  int maxX = [ix1, ix2, ix3].reduce((a, b) => a > b ? a : b);
  int minY = [iy1, iy2, iy3].reduce((a, b) => a < b ? a : b);
  int maxY = [iy1, iy2, iy3].reduce((a, b) => a > b ? a : b);

  // Clip to image boundaries
  minX = minX.clamp(0, image.width - 1);
  maxX = maxX.clamp(0, image.width - 1);
  minY = minY.clamp(0, image.height - 1);
  maxY = maxY.clamp(0, image.height - 1);

  // Scan through bounding box and check if each pixel is inside triangle
  for (int y = minY; y <= maxY; y++) {
    for (int x = minX; x <= maxX; x++) {
      if (pointInTriangle(x, y, ix1, iy1, ix2, iy2, ix3, iy3)) {
        image.setPixel(x, y, color);
      }
    }
  }
}

bool pointInTriangle(
  int px,
  int py,
  int x1,
  int y1,
  int x2,
  int y2,
  int x3,
  int y3,
) {
  int area = (x2 - x1) * (y3 - y1) - (x3 - x1) * (y2 - y1);
  int s = (x1 * y3 - x3 * y1) + (y1 - y3) * px + (x3 - x1) * py;
  int t = (x1 * y2 - x2 * y1) + (y1 - y2) * px + (x2 - x1) * py;

  if (area < 0) {
    s = -s;
    t = -t;
    area = -area;
  }

  return s > 0 && t > 0 && (s + t) < area;
}
