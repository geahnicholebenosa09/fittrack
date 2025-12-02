import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/activity.dart';
import '../providers/activity_provider.dart';
import 'package:uuid/uuid.dart';

class ActivityForm extends StatefulWidget {
  const ActivityForm({super.key});

  @override
  State<ActivityForm> createState() => _ActivityFormState();
}

class _ActivityFormState extends State<ActivityForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  String _selectedCategory = 'Cardio';

  static const List<String> _categories = [
    'Cardio',
    'Strength',
    'Yoga',
    'Stretching'
  ];

  // Updated map to include an emoji for each category
  static const Map<String, String> _categoryEmojis = {
    'Cardio': '🏃',
    'Strength': '💪',
    'Yoga': '🧘',
    'Stretching': '🤸',
  };

  static const Map<String, IconData> _categoryIcons = {
    'Cardio': Icons.run_circle_outlined,
    'Strength': Icons.fitness_center_outlined,
    'Yoga': Icons.self_improvement_outlined,
    'Stretching': Icons.accessibility_new_outlined,
  };

  double _estimateCalories(String category, double duration) {
    // Calorie estimation logic remains the same
    switch (category) {
      case 'Cardio':
        return duration * 8;
      case 'Strength':
        return duration * 6;
      case 'Yoga':
        return duration * 4;
      default:
        return duration * 5;
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text;
    // Safely parse the duration
    final duration = double.tryParse(_durationController.text) ?? 0.0;
    if (duration <= 0) return;

    final calories = _estimateCalories(_selectedCategory, duration);

    final activity = Activity(
      id: const Uuid().v4(),
      name: name,
      category: _selectedCategory,
      duration: duration,
      calories: calories,
      date: DateTime.now(),
    );

    Provider.of<ActivityProvider>(context, listen: false).addActivity(activity);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Colors.cyanAccent; // Consistent accent

    return Scaffold(
      appBar: AppBar(
        // *** CHANGE HERE: Replaced standard icon with an emoji Text widget ***
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          // Use a Text widget inside the IconButton for the emoji
          icon: const Text('⬅️', style: TextStyle(fontSize: 24)),
          splashRadius: 24, // Keep the splash effect
        ),

        // Added emoji to the title
        title: const Text("Log New Activity 📝", style: TextStyle(color: accentColor, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: accentColor),
      ),
      backgroundColor: Colors.black, // Dark background
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Activity Name Input
                _buildStyledTextFormField(
                  controller: _nameController,
                  labelText: "Activity Name",
                  // EMOJI ADDED to the label text
                  emoji: "🏷️",
                  icon: Icons.edit_note,
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 20),

                // Duration Input
                _buildStyledTextFormField(
                  controller: _durationController,
                  labelText: "Duration (min)",
                  // EMOJI ADDED to the label text
                  emoji: "⏰",
                  icon: Icons.timer_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 30),

                // Category Selection (Toggle Buttons)
                const Text(
                  "Exercise Category",
                  style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                // Toggle Button Group
                Wrap(
                  spacing: 12.0, // horizontal space
                  runSpacing: 12.0, // vertical space
                  children: _categories.map((category) {
                    final isSelected = _selectedCategory == category;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = category;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? accentColor.withOpacity(0.2) : Colors.white10,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? accentColor : Colors.white10,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Display the emoji and the icon together
                            Text(
                              _categoryEmojis[category]!,
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              category,
                              style: TextStyle(
                                color: isSelected ? accentColor : Colors.white70,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 40),

                // Submit button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentColor, // Vibrant accent color
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                    ),
                    child: const Text(
                      "Add Activity",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Custom widget for styled dark theme TextFormField - UPDATED TO TAKE EMOJI
  Widget _buildStyledTextFormField({
    required TextEditingController controller,
    required String labelText,
    required String emoji, // New parameter for emoji
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    const Color accentColor = Colors.cyanAccent;

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        // Updated label text to include the emoji
        labelText: "$emoji $labelText",
        labelStyle: const TextStyle(color: Colors.white70),
        prefixIcon: Icon(icon, color: accentColor),
        filled: true,
        fillColor: Colors.white10, // Subtle dark background
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: accentColor, width: 2), // Highlight on focus
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
      validator: (val) {
        if (val == null || val.isEmpty) {
          return "This field is required.";
        }
        if (keyboardType == TextInputType.number) {
          if (double.tryParse(val) == null) {
            return "Please enter a valid number.";
          }
          if (double.parse(val) <= 0) {
            return "Duration must be greater than zero.";
          }
        }
        return null;
      },
    );
  }
}