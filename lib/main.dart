import 'package:flutter/material.dart';
import 'backend/hive_boxes.dart';
import 'frontend/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveBoxes.initHive();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expenzy',
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Colors.black87,
          secondary: Colors.black54,
          surface: Colors.white,
          onSurface: Colors.black87,
          primaryContainer: Colors.white,
          onPrimaryContainer: Colors.black87,
        ),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: Colors.white,
          secondary: Colors.white70,
          surface: Color(0xFF121212),
          onSurface: Colors.white,
          primaryContainer: Color(0xFF1E1E1E),
          onPrimaryContainer: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.light,
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
    );
  }
}
