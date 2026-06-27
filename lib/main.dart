import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const WuziqiApp());
}

class WuziqiApp extends StatelessWidget {
  const WuziqiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '五子棋',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.brown,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.brown,
        brightness: Brightness.dark,
      ),
      home: const HomeScreen(),
    );
  }
}
