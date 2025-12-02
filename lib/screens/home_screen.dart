import 'package:fittrack/providers/activity_provider.dart';
import 'package:fittrack/screens/activity_form.dart';
import 'package:fittrack/screens/activity_log_screen.dart';
import 'package:fittrack/widgets/activity_item.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const List<String> _quotes = [
    "Push yourself because no one else is going to do it for you.",
    "Sweat is just fat crying.",
    "The only bad workout is the one that didn’t happen.",
    "Do something today that your future self will thank you for.",
    "Don’t limit your challenges. Challenge your limits.",
  ];

  @override
  Widget build(BuildContext context) {
    final activityData = Provider.of<ActivityProvider>(context);

    // Safe mutable quotes
    final List<String> quotesCopy = List.of(_quotes);
    quotesCopy.shuffle();
    final String randomQuote = quotesCopy.first;

    final now = DateTime.now();

    // Prepare last 7 days data for chart
    List<BarChartGroupData> barGroups = [];
    double maxMinutes = 100.0;
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final totalMinutes = activityData.totalMinutesOn(day);
      if (totalMinutes > maxMinutes) {
        maxMinutes = totalMinutes.toDouble();
      }

      barGroups.add(
        BarChartGroupData(
          x: 6 - i,
          barRods: [
            BarChartRodData(
              toY: totalMinutes.toDouble(),
              // Use a gradient for a modern look
              gradient: LinearGradient(
                colors: [Colors.cyanAccent, Colors.blue.shade700],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              width: 12,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }
    final chartMaxY = (maxMinutes / 20).ceil() * 20.0;

    // Achievement badges logic
    String badge = "";
    String badgeEmoji = "";
    if (activityData.streak >= 30) {
      badge = "Gold";
      badgeEmoji = "🥇";
    } else if (activityData.streak >= 7) {
      badge = "Silver";
      badgeEmoji = "🥈";
    } else if (activityData.streak >= 3) {
      badge = "Bronze";
      badgeEmoji = "🥉";
    }

    // Color and emoji based on goal progress
    final progress = (activityData.totalMinutes / activityData.dailyGoalMinutes).clamp(0.0, 1.0);
    Color progressColor = Colors.redAccent;
    String goalStatusEmoji = "💪";
    if (progress >= 1.0) {
      progressColor = Colors.lightGreenAccent;
      goalStatusEmoji = "🎯";
    } else if (progress > 0.8) {
      progressColor = Colors.lightGreenAccent;
      goalStatusEmoji = "🔥";
    } else if (progress > 0.5) {
      progressColor = Colors.orangeAccent;
      goalStatusEmoji = "🏃";
    }

    // Get the 3 most recent activities
    final sortedActivities = activityData.activities.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    final recentActivities = sortedActivities.take(3).toList();


    return Scaffold(
      appBar: AppBar(
        title: Text(
          "FitTrack $goalStatusEmoji",
          style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.cyanAccent),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        actions: [ // Added History button to AppBar
          IconButton(
            icon: const Text('🗓️', style: TextStyle(fontSize: 24)),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (ctx) => const ActivityLogScreen()),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      backgroundColor: Colors.black,
      body: Column(
        children: [
          // 1. Goal Progress Indicator (Circular & Central)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 8,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${(progress * 100).toStringAsFixed(0)}%",
                        style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: progressColor),
                      ),
                      const Text(
                        "GOAL",
                        style: TextStyle(fontSize: 12, color: Colors.white70),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2. Daily Summary + Achievement
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatCard(context, "Minutes", "${activityData.totalMinutes}", "⏱️", Colors.cyanAccent),
                    _buildStatCard(context, "Calories", "${activityData.totalCalories.toStringAsFixed(0)}", "🔥", Colors.orangeAccent),
                    _buildStatCard(context, "Streak", "${activityData.streak}", "🗓️", Colors.lightGreenAccent),
                  ],
                ),
                if (badge.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.lightGreenAccent.withOpacity(0.3)),
                    ),
                    child: Center(
                      child: Text(
                        "Achievement Unlocked: $badgeEmoji $badge",
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.lightGreenAccent),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // 3. Weekly chart
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SizedBox(
              height: 150,
              child: BarChart(
                BarChartData(
                  maxY: chartMaxY > 0 ? chartMaxY : 120,
                  barGroups: barGroups,
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: Colors.white10,
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final day = now.subtract(Duration(days: 6 - value.toInt()));
                          return Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: Text(DateFormat.E().format(day), style: const TextStyle(color: Colors.white70, fontSize: 10)),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        interval: (chartMaxY > 0 ? chartMaxY : 120) / 4,
                        getTitlesWidget: (value, meta) {
                          return Text(value.toInt().toString(), style: const TextStyle(color: Colors.white54, fontSize: 10));
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 4. Motivational quote
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.cyanAccent.withOpacity(0.1)),
            ),
            child: Text(
              "“$randomQuote”",
              style: const TextStyle(
                fontSize: 14,
                color: Colors.white70,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 16),

          // 5. Activity history (Recent Activities + View All Button)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Recent Activities",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (ctx) => const ActivityLogScreen()),
                    );
                  },
                  child: const Text(
                    "View All History >",
                    style: TextStyle(color: Colors.cyanAccent),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: activityData.activities.isEmpty
                ? const Center(
              child: Text(
                "No exercises yet. Tap + to add one! 📝",
                style: TextStyle(fontSize: 16, color: Colors.white54),
              ),
            )
                : ListView.builder(
              // Show only the 3 most recent activities on the dashboard
              itemCount: recentActivities.length,
              itemBuilder: (context, index) {
                final activity = recentActivities[index];
                return ActivityItem(activity: activity);
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ActivityForm()),
          );
        },
        backgroundColor: Colors.cyanAccent,
        foregroundColor: Colors.black,
        child: const Text(
          "+",
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // Helper function updated to include emoji parameter
  Widget _buildStatCard(BuildContext context, String title, String value, String emoji, Color color) {
    return Expanded(
      child: Card(
        color: Colors.white10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(
                "$emoji $value", // Display emoji next to the value
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white60,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}