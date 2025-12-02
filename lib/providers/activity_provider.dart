import 'package:flutter/material.dart';
import '../models/activity.dart';

class ActivityProvider extends ChangeNotifier {
  final List<Activity> _activities = [];
  double dailyGoalMinutes = 60;

  // Return a copy of activities
  List<Activity> get activities => List.unmodifiable(_activities);

  // Add new activity
  void addActivity(Activity activity) {
    _activities.add(activity);
    notifyListeners();
  }

  // Remove activity by id
  void removeActivity(String id) {
    _activities.removeWhere((a) => a.id == id);
    notifyListeners();
  }

  // Total minutes for all activities
  double get totalMinutes =>
      _activities.fold(0.0, (double sum, a) => sum + a.duration);

  // Total calories for all activities
  double get totalCalories =>
      _activities.fold(0.0, (double sum, a) => sum + a.calories);

  // Calculate streak in consecutive days
  int get streak {
    if (_activities.isEmpty) return 0;

    // Sort descending by date
    final List<Activity> sorted = List.from(_activities)
      ..sort((a, b) => b.date.compareTo(a.date));

    int streakCount = 0;
    DateTime current = DateTime.now();

    for (var activity in sorted) {
      final activityDate = DateTime(
          activity.date.year, activity.date.month, activity.date.day);
      final today = DateTime(current.year, current.month, current.day);

      if (activityDate == today || activityDate == today.subtract(const Duration(days: 1))) {
        streakCount++;
        current = current.subtract(const Duration(days: 1));
      } else if (activityDate.isBefore(today.subtract(Duration(days: streakCount)))) {
        break;
      }
    }

    return streakCount;
  }

  // Get total minutes for a specific day
  double totalMinutesOn(DateTime day) {
    return _activities
        .where((a) =>
    a.date.year == day.year &&
        a.date.month == day.month &&
        a.date.day == day.day)
        .fold(0.0, (double sum, a) => sum + a.duration);
  }

  // Get total calories for a specific day
  double totalCaloriesOn(DateTime day) {
    return _activities
        .where((a) =>
    a.date.year == day.year &&
        a.date.month == day.month &&
        a.date.day == day.day)
        .fold(0.0, (double sum, a) => sum + a.calories);
  }
}