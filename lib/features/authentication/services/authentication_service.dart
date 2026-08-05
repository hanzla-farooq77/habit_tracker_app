import 'package:firebase_auth/firebase_auth.dart';
import 'package:habit_tracker_app/constants/widgets/fluttertoast.dart';
import '../../MainScreen/service/habit_service.dart';

class AuthenticationService {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final HabitService _habitService = HabitService();

  Future<UserCredential?> signUpWithEmail(String email, String password) async {
    try {
      final result = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _habitService.initUserBox();
      await _habitService.ClearHabits();

      SimpleToast.success("Account Created Successfully");
      return result;

    } on FirebaseAuthException catch (e) {
      SimpleToast.error(e.message ?? "Signup failed");
      return null;
    } catch (e) {
      SimpleToast.error(e.toString());
      return null;
    }
  }

  Future<UserCredential?> loginWithEmail(String email, String password) async {
    try {
      final result = await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _habitService.initUserBox();
      await _habitService.syncFromFirestore();

      return result;

    } on FirebaseAuthException catch (e) {
      SimpleToast.error(e.message ?? "Login failed");
      return null;
    } catch (e) {
      SimpleToast.error(e.toString());
      return null;
    }
  }

  Future<void> resetEmailPassword(String email) async {
    try {
      await auth.sendPasswordResetEmail(email: email);
      SimpleToast.success("Password reset email sent");
    } on FirebaseAuthException catch (e) {
      SimpleToast.error(e.message ?? "Something went wrong");
    }
  }

  Future<void> logout() async {
    try {
      await _habitService.deleteUserBox();

      await FirebaseAuth.instance.signOut();

      SimpleToast.show("Logged Out");

    } catch (e) {
      SimpleToast.error("Logout failed: $e");
    }
  }

  User? get currentUser {
    return auth.currentUser;
  }

  Stream<User?> get authStateChanges {
    return auth.authStateChanges();
  }
}