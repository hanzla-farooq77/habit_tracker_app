import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:habit_tracker_app/features/authentication/provider/authentication_provider.dart';
import 'package:habit_tracker_app/features/authentication/screens/loginscreen.dart';
import '../MainScreen/screen/Main_Screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool showSplash = true;

  @override
  void initState() {
    super.initState();
    startTimer();
  }

  Future<void> startTimer() async {
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        showSplash = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (showSplash) {
      return const _SplashBranding();
    }

    final authState = ref.watch(AuthStateProvider);

    return authState.when(
      data: (user) {
        if (user != null && user.emailVerified) {
          return const HomeScreen();
        }else{
          return const LoginScreen();
        }
      },

      loading: () => const _SplashBranding(),

      error: (error, stackTrace) {
        return const LoginScreen();
      },
    );
  }
}

class _SplashBranding extends StatelessWidget {
  const _SplashBranding({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Container(
              width: 90,
              height: 90,

              decoration: BoxDecoration(
                color: colors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),

              child: Icon(
                Icons.check_circle_outline,
                color: colors.primary,
                size: 48,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "Habit Tracker",
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 8),

            Text(
              "Build Better Habits Daily",
              style: Theme.of(context).textTheme.bodyMedium,
            ),

            const SizedBox(height: 40),

            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}
