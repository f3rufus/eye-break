import 'package:flutter/material.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadSavedTheme();
  await loadSavedLocale();
  runApp(const EyeBreakApp());
}
