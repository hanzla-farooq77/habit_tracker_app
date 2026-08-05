import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_tracker_app/constants/widgets/fluttertoast.dart';
import 'package:habit_tracker_app/features/MainScreen/service/habit_service.dart';
import 'package:habit_tracker_app/features/authentication/provider/authentication_provider.dart';
import 'package:habit_tracker_app/features/authentication/screens/signupscreen.dart';

import '../../MainScreen/screen/Main_Screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  bool obscurePassword = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();

    super.dispose();
  }

  String? emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Email is required";
    }

    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!regex.hasMatch(value)) {
      return "Enter valid email";
    }

    return null;
  }

  String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Password is required";
    }

    if (value.length < 8) {
      return "Password must be 8 characters";
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.06),

          child: Form(
            key: formKey,

            child: Column(
              children: [
                SizedBox(height: size.height * 0.08),

                Container(
                  height: 85,

                  width: 85,

                  decoration: BoxDecoration(
                    color: colors.primary,

                    borderRadius: BorderRadius.circular(25),
                  ),

                  child: const Icon(
                    Icons.school_rounded,

                    size: 45,

                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                Text(
                  "Welcome Back ",

                  style: GoogleFonts.poppins(
                    fontSize: 24,

                    fontWeight: FontWeight.w600,

                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Continue your smart learning journey",

                  style: GoogleFonts.poppins(
                    fontSize: 14,

                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 40),

                TextFormField(
                  controller: emailController,

                  validator: emailValidator,

                  keyboardType: TextInputType.emailAddress,

                  decoration: InputDecoration(
                    labelText: "Email",

                    labelStyle: GoogleFonts.poppins(),

                    prefixIcon: const Icon(Icons.email_outlined),
                  ),
                ),

                const SizedBox(height: 18),

                TextFormField(
                  controller: passwordController,

                  validator: passwordValidator,

                  obscureText: obscurePassword,

                  decoration: InputDecoration(
                    labelText: "Password",

                    labelStyle: GoogleFonts.poppins(),

                    prefixIcon: const Icon(Icons.lock_outline),

                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscurePassword = !obscurePassword;
                        });
                      },

                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                ),

                Consumer(
                  builder:
                      (BuildContext context, WidgetRef ref, Widget? child) {
                        final auth = ref.read(AuthenticationProvider);
                        return Align(
                          alignment: Alignment.centerRight,

                          child: TextButton(
                            onPressed: () async {
                              await auth.resetEmailPassword(
                                emailController.text.trim(),
                              );
                              SimpleToast.show(
                                "Reset Link Has Been Sent to your Email",
                              );
                            },

                            child: Text(
                              "Forgot Password?",
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                ),

                const SizedBox(height: 10),

                Consumer(
                  builder:
                      (BuildContext context, WidgetRef ref, Widget? child) {
                        final auth = ref.read(AuthenticationProvider);
                        return SizedBox(
                          width: double.infinity,

                          height: 55,

                          child: ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                                    try {
                                      setState(() {
                                        isLoading = true;
                                      });

                                      final result = await auth.loginWithEmail(
                                        emailController.text.trim(),

                                        passwordController.text.trim(),
                                      );

                                      if (result != null) {
                                         final Data = HabitService();
                                          Data.syncFromFirestore();
                                        SimpleToast.success("Logged In Successfully");
                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const HomeScreen(),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      SimpleToast.error(e.toString());
                                    } finally {
                                      if (mounted) {
                                        setState(() {
                                          isLoading = false;
                                        });
                                      }
                                    }
                                  },

                            child: isLoading
                                ? const SizedBox(
                                    height: 24,
                                    width: 24,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    "Login",
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        );
                      },
                ),

                const SizedBox(height: 25),

                Row(
                  children: [
                    const Expanded(child: Divider()),
                  ],
                ),

                const SizedBox(height: 25),
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,

                  children: [
                    Text(
                      "Don't have an account?",

                      style: GoogleFonts.poppins(),
                    ),

                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SignupScreen(),
                          ),
                        );
                      },

                      child: Text(
                        "Sign Up",

                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
