import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class BackgroundGenerator extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Create gradient sky background
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF87CEEB), // Sky blue
          Color(0xFFE6F3FF), // Light blue
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), skyPaint);

    // Draw distant mountains/hills
    final mountainPaint = Paint()
      ..color = const Color(0xFF2F4F4F).withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, size.height * 0.7);

    // Create a series of mountain peaks
    for (double x = 0; x < size.width; x += 100) {
      path.lineTo(x + 50, size.height * 0.5);
      path.lineTo(x + 100, size.height * 0.7);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, mountainPaint);

    // Draw distant trees
    final treePaint = Paint()
      ..color = const Color(0xFF1B4D3E).withOpacity(0.3)
      ..style = PaintingStyle.fill;

    for (double x = 20; x < size.width; x += 60) {
      drawTree(canvas, treePaint, x, size.height * 0.7, 40);
    }
  }

  void drawTree(Canvas canvas, Paint paint, double x, double y, double size) {
    final path = Path();

    // Tree triangle
    path.moveTo(x, y);
    path.lineTo(x - size / 2, y + size);
    path.lineTo(x + size / 2, y + size);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Future<void> generateBackgroundImage() async {
  // Create a picture recorder
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  // Define the size of the image (1280x720 is common for backgrounds)
  const size = Size(1280, 720);

  // Paint the background
  final painter = BackgroundGenerator();
  painter.paint(canvas, size);

  // Convert to an image
  final picture = recorder.endRecording();
  final image = await picture.toImage(size.width.toInt(), size.height.toInt());
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

  if (byteData != null) {
    final buffer = byteData.buffer.asUint8List();
    final file = File('assets/images/forest_back.png');
    await file.writeAsBytes(buffer);
  }
}
