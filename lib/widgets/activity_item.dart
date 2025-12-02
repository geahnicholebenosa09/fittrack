import 'package:flutter/material.dart';
import '../models/activity.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/activity_provider.dart';

class ActivityItem extends StatelessWidget {
  final Activity activity;
  const ActivityItem({super.key, required this.activity});

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Colors.cyanAccent;
    final formattedDate = DateFormat('MMM dd, yyyy – HH:mm').format(activity.date);

    // Determine category specific details
    Map<String, dynamic> categoryDetails = _getCategoryDetails(activity.category);
    final String emoji = categoryDetails['emoji'];
    final Color categoryColor = categoryDetails['color'];
    final IconData icon = categoryDetails['icon'];

    return Dismissible(
      key: ValueKey(activity.id),
      // This is the visual feedback when swiping to delete
      background: Container(
        color: Colors.red.shade900,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_forever, color: Colors.white, size: 30),
      ),
      direction: DismissDirection.endToStart, // Only swipe from right to delete
      onDismissed: (_) {
        // Removes the activity from the provider
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${activity.name} removed.')),
        );
        Provider.of<ActivityProvider>(context, listen: false)
            .removeActivity(activity.id);
      },
      child: Container(
        // Use a container for a darker, elevated card effect
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white10, // Dark background for the item
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              // 1. Icon & Emoji Section (Leading)
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  // Display the category emoji
                  child: Text(emoji, style: const TextStyle(fontSize: 24)),
                ),
              ),
              const SizedBox(width: 16),

              // 2. Activity Details (Middle)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Activity Name (Title)
                    Text(
                      activity.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),

                    // Category and Date (Subtitle)
                    Row(
                      children: [
                        // Category Icon
                        Icon(icon, size: 14, color: categoryColor),
                        const SizedBox(width: 4),
                        Text(
                          activity.category,
                          style: TextStyle(fontSize: 12, color: categoryColor),
                        ),
                        const SizedBox(width: 10),
                        // Time Icon
                        const Icon(Icons.access_time, size: 14, color: Colors.white54),
                        const SizedBox(width: 4),
                        // Display the time
                        Text(
                          DateFormat('HH:mm').format(activity.date),
                          style: const TextStyle(fontSize: 12, color: Colors.white54),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // 3. Stats Section (Trailing)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Duration
                  Row(
                    children: [
                      Text(
                        "${activity.duration.toStringAsFixed(0)}",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, color: accentColor, fontSize: 16),
                      ),
                      const Text(" min", style: TextStyle(color: Colors.white70)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Calories
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department, size: 14, color: Colors.orangeAccent),
                      const SizedBox(width: 4),
                      Text(
                        "${activity.calories.toStringAsFixed(0)} kcal",
                        style: const TextStyle(color: Colors.orangeAccent, fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to get details based on activity category
  Map<String, dynamic> _getCategoryDetails(String category) {
    switch (category) {
      case 'Cardio':
        return {'emoji': '🏃', 'icon': Icons.directions_run, 'color': Colors.redAccent};
      case 'Strength':
        return {'emoji': '💪', 'icon': Icons.fitness_center, 'color': Colors.lightGreenAccent};
      case 'Yoga':
        return {'emoji': '🧘', 'icon': Icons.self_improvement, 'color': Colors.purpleAccent};
      case 'Stretching':
        return {'emoji': '🤸', 'icon': Icons.accessibility_new, 'color': Colors.blueAccent};
      default:
        return {'emoji': '❓', 'icon': Icons.help_outline, 'color': Colors.grey};
    }
  }
}