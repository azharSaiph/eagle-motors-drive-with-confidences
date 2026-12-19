import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(const EagleMotorsApp());
}

class EagleMotorsApp extends StatelessWidget {
  const EagleMotorsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Eagle Motors',
      debugShowCheckedModeBanner: false,
      theme: buildEagleTheme(),
      home: const SplashScreen(),
    );
  }
}
