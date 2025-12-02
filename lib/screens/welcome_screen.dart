import 'package:flutter/material.dart';
// Make sure to import your HomeScreen as we will navigate there
import 'home_screen.dart'; // <--- Ensure this import path is correct

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Define your consistent accent color
    const Color accentColor = Colors.cyanAccent;
    const Color darkBackground = Colors.black;

    return Scaffold(
      backgroundColor: darkBackground, // Set the background to dark
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40.0), // Increased padding for a more spacious feel
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. App Logo/Hero Section - Using a large emoji for visual appeal
              const Text(
                "🚀", // A more dynamic emoji for a welcome screen
                style: TextStyle(fontSize: 96),
              ),
              const SizedBox(height: 40), // More spacing

              // 2. Main Title
              const Text(
                "Welcome to FitTrack!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: accentColor, // Use your accent color for the title
                  fontSize: 38, // Larger font size
                  fontWeight: FontWeight.w900, // Extra bold
                  letterSpacing: 1.8, // Add some letter spacing
                ),
              ),
              const SizedBox(height: 20), // Spacing between title and subtitle

              // 3. Subtitle/Slogan
              const Text(
                "Your ultimate companion for tracking workouts, burning calories, and smashing your fitness goals. Let's get started!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70, // Slightly desaturated white for subtitle
                  fontSize: 18,
                  height: 1.6, // Improved line spacing
                ),
              ),
              const SizedBox(height: 80), // More space before the button

              // 4. Call to Action Button
              SizedBox(
                width: double.infinity, // Make button fill width
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to the HomeScreen and replace the current route
                    // This prevents the user from going back to the welcome screen
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (ctx) => const HomeScreen(),
                      ),
                    );
                  },

                  label: const Text(
                    "START YOUR JOURNEY",
                    style: TextStyle(
                      fontSize: 20, // Larger text
                      fontWeight: FontWeight.bold,
                      color: darkBackground, // Text color to contrast with accent
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor, // Use accent color for button
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20), // Generous padding
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15), // Rounded corners
                    ),
                    elevation: 8, // Add some shadow for depth
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}