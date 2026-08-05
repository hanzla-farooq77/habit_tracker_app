import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:habit_tracker_app/constants/widgets/fluttertoast.dart';
import 'package:hive/hive.dart';
import '../model/habit_model.dart';

class HabitService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  String get _userBoxName => "HabitBox_${FirebaseAuth.instance.currentUser?.uid ?? 'guest'}";

  Box<HabitModel> get habitbox {
    final boxName = _userBoxName;
    if (!Hive.isBoxOpen(boxName)) {
      return Hive.box<HabitModel>(boxName);
    }
    return Hive.box<HabitModel>(boxName);
  }

  String get UserID => FirebaseAuth.instance.currentUser?.uid ?? "";

  Future<void> initUserBox() async {
    final boxName = _userBoxName;
    if (!Hive.isBoxOpen(boxName)) {
      await Hive.openBox<HabitModel>(boxName);
    }
  }

  Future<void> SaveHabit(HabitModel habit) async {
    await initUserBox();
    await habitbox.put(habit.id, habit);

    if (UserID.isEmpty) {
      habit.status = 'pending';
      await habit.save();
      return;
    }

    try {
      await firestore
          .collection("users")
          .doc(UserID)
          .collection("Habits")
          .doc(habit.id)
          .set(habit.toMap());
      habit.status = "synced";
      await habit.save();
    } catch (e) {
      habit.status = 'pending';
      await habit.save();
    }
  }

  List<HabitModel> GetAllHabits() {
    return habitbox.values.toList();
  }

  Future<void> DeleteHabit(String HabitId) async {
    await initUserBox();
    await habitbox.delete(HabitId);

    if (UserID.isEmpty) return;

    try {
      await firestore
          .collection("users")
          .doc(UserID)
          .collection("Habits")
          .doc(HabitId)
          .delete();
    } catch (e) {
      SimpleToast.error(e.toString());
    }
  }

  Future<void> syncFromFirestore() async {
    if (UserID.isEmpty) return;

    try {
      await initUserBox();
      await habitbox.clear();

      final snapshot = await firestore
          .collection('users')
          .doc(UserID)
          .collection('Habits')
          .get();

      for (var doc in snapshot.docs) {
        final habit = HabitModel.fromMap(doc.data());
        await habitbox.put(habit.id, habit);
      }
    } catch (e) {
      SimpleToast.error(e.toString());
    }
  }

  Future<void> ClearHabits() async {
    try {
      final boxName = _userBoxName;
      if (Hive.isBoxOpen(boxName)) {
        final box = Hive.box<HabitModel>(boxName);
        await box.clear();
      }
    } catch (e) {
      SimpleToast.error(e.toString());
    }
  }

  Future<void> deleteUserBox() async {
    try {
      final boxName = _userBoxName;
      if (Hive.isBoxOpen(boxName)) {
        await Hive.box<HabitModel>(boxName).clear();
        await Hive.deleteBoxFromDisk(boxName);
      }
    } catch (e) {
      SimpleToast.error(e.toString());
    }
  }

  Future<void> syncPendingHabits() async {
    if (UserID.isEmpty) return;

    final pendingHabits = habitbox.values
        .where((h) => h.status == 'pending')
        .toList();

    for (var habit in pendingHabits) {
      try {
        await firestore
            .collection('users')
            .doc(UserID)
            .collection('Habits')
            .doc(habit.id)
            .set(habit.toMap());

        habit.status = 'synced';
        await habit.save();
      } catch (e) {
        SimpleToast.error(e.toString());
      }
    }
  }
}