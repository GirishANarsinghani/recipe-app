import 'package:flutter/material.dart';
import 'package:recipe/app.dart';
import 'package:recipe/core/di/injection_container.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(const RecipeApp());
}
