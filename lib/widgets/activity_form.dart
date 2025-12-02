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
    'Stretching',
  ];

  // Calculate calories based on category
  double _estimateCalories(String category, double duration) {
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
    final duration = double.parse(_durationController.text);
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

    Navigator.pop(context); // Go back to HomeScreen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Activity")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Activity Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Activity Name"),
                validator: (val) =>
                val!.isEmpty ? "Enter activity name" : null,
              ),
              const SizedBox(height: 12),

              // Duration
              TextFormField(
                controller: _durationController,
                decoration:
                const InputDecoration(labelText: "Duration (minutes)"),
                keyboardType: TextInputType.number,
                validator: (val) =>
                val!.isEmpty ? "Enter duration in minutes" : null,
              ),
              const SizedBox(height: 12),

              // Category Dropdown
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                items: _categories
                    .map((cat) =>
                    DropdownMenuItem(value: cat, child: Text(cat)))
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedCategory = val!;
                  });
                },
                decoration:
                const InputDecoration(labelText: "Exercise Category"),
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _submit,
                child: const Text("Add Activity"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
