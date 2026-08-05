import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/habit_model.dart';
import '../service/habit_service.dart';

final habitServiceProvider = Provider<HabitService>((ref) {
  return HabitService();
});

final habitListProvider =
    AsyncNotifierProvider<HabitListNotifier, List<HabitModel>>(
      HabitListNotifier.new,
    );

class HabitListNotifier extends AsyncNotifier<List<HabitModel>> {
  @override

  Future<List<HabitModel>> build() async {
    final service = ref.read(habitServiceProvider);
    await service.syncFromFirestore();
    return service.GetAllHabits();
  }


  Future<void> updateHabit(HabitModel habit, {String? newTitle, String? newDescription}) async {
    final habitService = ref.read(habitServiceProvider);
    if (newTitle != null) habit.title = newTitle;
    if (newDescription != null) habit.description = newDescription;
    habit.lastModified = DateTime.now();
    await habitService.SaveHabit(habit);
    state = AsyncData(habitService.GetAllHabits());
  }

  Future<void> addHabit(HabitModel habit) async {
    final service = ref.read(habitServiceProvider);
    await service.SaveHabit(habit);
    state = AsyncData(service.GetAllHabits());
  }

  Future<void> deleteHabit(String habitId) async {
    final service = ref.read(habitServiceProvider);
    await service.DeleteHabit(habitId);
    state = AsyncData(service.GetAllHabits());
  }

  Future<void> toggleCompletion(HabitModel habit) async {
    final today = DateTime.now();
    final todayString =
        "${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}";

    final updatedDates = List<String>.from(habit.completedDates);

    if (updatedDates.contains(todayString)) {
      updatedDates.remove(todayString);
    } else {
      updatedDates.add(todayString);
    }

    habit.completedDates = updatedDates;
    habit.lastModified = DateTime.now();

    final habitService = ref.read(habitServiceProvider);
    await habitService.SaveHabit(habit);

    state = AsyncData(habitService.GetAllHabits());
  }
}
