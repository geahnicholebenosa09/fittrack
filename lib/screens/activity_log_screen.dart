// lib/screens/activity_log_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';
import '../widgets/activity_item.dart';

class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final activityData = Provider.of<ActivityProvider>(context);
    const Color accentColor = Colors.cyanAccent;

    // Sort activities by date, newest first
    final sortedActivities = activityData.activities.toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    return Scaffold(
      appBar: AppBar(
        // 1. Remove the automatic back button
        automaticallyImplyLeading: false,

        // 2. Add a custom leading widget with the emoji and navigation logic
        leading: IconButton(
          // Use the Text widget to render the emoji
          icon: const Text("⬅️", style: TextStyle(fontSize: 24)),
          onPressed: () {
            // This is the action that navigates back to the previous screen (HomeScreen)
            Navigator.pop(context);
          },
        ),

        // 3. Keep the title centered and styled
        title: const Text(
          "Activity History 📚",
          style: TextStyle(fontWeight: FontWeight.bold, color: accentColor),
        ),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: accentColor),
        centerTitle: true,
      ),
      backgroundColor: Colors.black,
      body: sortedActivities.isEmpty
          ? const Center(
        child: Text(
          "No exercises logged yet. Start tracking to see your history!",
          style: TextStyle(fontSize: 16, color: Colors.white54),
          textAlign: TextAlign.center,
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.only(top: 8.0, bottom: 80.0), // Padding to keep FAB clear
        itemCount: sortedActivities.length,
        itemBuilder: (context, index) {
          final activity = sortedActivities[index];
          return ActivityItem(activity: activity);
        },
      ),
    );
  }
}