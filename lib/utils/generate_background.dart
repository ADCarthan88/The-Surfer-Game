import 'package:flutter/material.dart';
import 'package:forest_surfer/utils/background_generator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await generateBackgroundImage();
  print('Background image generated successfully!');
}
