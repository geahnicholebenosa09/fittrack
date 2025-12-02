import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/activity_provider.dart';
import 'screens/welcome_screen.dart'; // Ensure this path is correct


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Provider Setup: Makes ActivityProvider available to the entire app
    return ChangeNotifierProvider(
      create: (context) => ActivityProvider(),
      child: MaterialApp(
        title: 'FitTrack',
        debugShowCheckedModeBanner: false,
        theme: _buildVibrantDarkTheme(), // 2. Theme Setup
        // 3. Initial Screen: Starts the user on the WelcomeScreen
        home: const WelcomeScreen(),
      ),
    );
  }

  // Define the custom Vibrant Dark Theme
  ThemeData _buildVibrantDarkTheme() {
    const Color accentColor = Colors.cyanAccent;
    const Color darkBackground = Colors.black;

    return ThemeData(
      // Global background color
      scaffoldBackgroundColor: darkBackground,
      // Color scheme for general widgets
      colorScheme: const ColorScheme.dark(
        primary: accentColor,
        secondary: Colors.orangeAccent,
        surface: darkBackground,
        background: darkBackground,
      ),
      // App Bar Styling
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        foregroundColor: accentColor,
        elevation: 0,
        centerTitle: true,
      ),
      // Button Styling
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentColor,
          foregroundColor: darkBackground,
        ),
      ),
      // Text Input Styling (Ensures consistency with ActivityForm)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white10,
        labelStyle: const TextStyle(color: Colors.white70),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: accentColor, width: 2),
        ),
      ),
      // Global Text Styling
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: Colors.white),
        bodyMedium: TextStyle(color: Colors.white70),
        titleLarge: TextStyle(color: Colors.white),
      ).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
    );
  }
}