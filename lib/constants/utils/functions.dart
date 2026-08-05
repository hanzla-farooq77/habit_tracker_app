import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:habit_tracker_app/features/MainScreen/model/habit_model.dart';

class Functions {

  String getWeekDay() {
    final weekday = DateTime.now().weekday;
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }

  String dateString(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }


  bool shouldShowToday(HabitModel habit) {
    if (habit.frequency == 'Daily') return true;
    if (habit.frequency == 'Weekly') return true;
    if (habit.frequency == 'Custom') {
      return habit.customDays.contains(getWeekDay());
    }
    return true;
  }

  bool isCompletedToday(HabitModel habit) {
    return habit.completedDates.contains(dateString(DateTime.now()));
  }


  IconData getIconFromName(String name) {
    switch (name) {
      case 'water_drop_outlined':
        return Icons.water_drop_outlined;
      case 'fitness_center':
        return Icons.fitness_center;
      case 'book_outlined':
        return Icons.book_outlined;
      case 'bedtime_outlined':
        return Icons.bedtime_outlined;
      case 'self_improvement':
        return Icons.self_improvement;
      case 'restaurant_outlined':
        return Icons.restaurant_outlined;
      default:
        return Icons.emoji_events_outlined;
    }
  }

  String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String getUserName() {
    final user = FirebaseAuth.instance.currentUser;
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user.displayName!;
    }
    if (user?.email != null) {
      return user!.email!.split('@')[0];
    }
    return 'User Logged Out';
  }


  int calculateOverallStreak(List<HabitModel> allHabits) {
    if (allHabits.isEmpty) return 0;

    int streak = 0;
    DateTime checkDate = DateTime.now();

    while (true) {
      final dateStr = dateString(checkDate);
      final completedThisDay =
      allHabits.any((habit) => habit.completedDates.contains(dateStr));

      if (completedThisDay) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }
}