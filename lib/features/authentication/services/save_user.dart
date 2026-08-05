import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:habit_tracker_app/features/UserProfile/model/user_model.dart';

class SaveUserService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> SaveUser(UserModel user) async {
    await firestore.collection("UserData").doc(user.uid).set(user.toMap());
  }
}
