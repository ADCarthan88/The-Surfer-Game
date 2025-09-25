import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'dart:ui' as ui;

void main() {
  runApp(const BackgroundGeneratorApp());
}

class BackgroundGeneratorApp extends StatelessWidget {
  const BackgroundGeneratorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: RepaintBoundary(
          child: CustomPaint(
            painter: BackgroundGenerator(),
            child: Center(
              child: ElevatedButton(
                onPressed: () async {
                  await saveScreenshot(context);
                },
                child: const Text('Save Background'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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

Future<void> saveScreenshot(BuildContext context) async {
  try {
    final boundary = context.findRenderObject() as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

    if (byteData != null) {
      final buffer = byteData.buffer.asUint8List();
      final file = File('assets/images/forest_back.png');
      await file.writeAsBytes(buffer);
      print('Background saved successfully!');
    }
  } catch (e) {
    print('Error saving background: $e');
  }
}
