import 'package:flutter/material.dart';
import 'screens/menu_screen.dart';

void main() {
  runApp(const ForestSurferGame());
}

class ForestSurferGame extends StatelessWidget {
  const ForestSurferGame({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Forest Surfer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.green,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const MenuScreen(),
    );
  }
}
