
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/authentication_service.dart';

final AuthenticationProvider = Provider<AuthenticationService>((ref){
  return AuthenticationService();
});

final AuthStateProvider = StreamProvider<User?>((ref){
 final authService = ref.watch(AuthenticationProvider);
 return authService.authStateChanges;
});