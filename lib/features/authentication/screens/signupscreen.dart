import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_tracker_app/constants/widgets/fluttertoast.dart';
import 'package:habit_tracker_app/features/authentication/provider/authentication_provider.dart';
import 'package:habit_tracker_app/features/authentication/screens/loginscreen.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();

  final emailController = TextEditingController();

  final passwordController = TextEditingController();

  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;

  bool obscureConfirmPassword = true;

  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  String? nameValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Name is required";
    }

    if (value.trim().length < 3) {
      return "Name must contain 3 characters";
    }

    return null;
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

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return "Add one uppercase letter";
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return "Add one number";
    }

    return null;
  }

  String? confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Confirm password";
    }

    if (value != passwordController.text) {
      return "Password does not match";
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
                SizedBox(height: size.height * 0.06),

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
                  "Create Account",

                  style: GoogleFonts.poppins(
                    fontSize: 28,

                    fontWeight: FontWeight.w600,

                    color: colors.onSurface,
                  ),
                ),

                const SizedBox(height: 35),

                TextFormField(
                  controller: nameController,

                  validator: nameValidator,

                  decoration: const InputDecoration(
                    labelText: "Full Name",

                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: emailController,

                  validator: emailValidator,

                  decoration: const InputDecoration(
                    labelText: "Email",

                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: passwordController,

                  validator: passwordValidator,

                  obscureText: obscurePassword,

                  decoration: InputDecoration(
                    labelText: "Password",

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

                const SizedBox(height: 16),

                TextFormField(
                  controller: confirmPasswordController,

                  validator: confirmPasswordValidator,

                  obscureText: obscureConfirmPassword,

                  decoration: InputDecoration(
                    labelText: "Confirm Password",

                    prefixIcon: const Icon(Icons.lock_reset),

                    suffixIcon: IconButton(
                      onPressed: () {
                        setState(() {
                          obscureConfirmPassword = !obscureConfirmPassword;
                        });
                      },

                      icon: Icon(
                        obscureConfirmPassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                Consumer(
                  builder:
                      (BuildContext context, WidgetRef ref, Widget? child) {
                        final auth = ref.watch(AuthenticationProvider);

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

                                      final result = await auth.signUpWithEmail(
                                        emailController.text.trim(),
                                        passwordController.text.trim(),
                                      );

                                      if (result != null) {
                                        SimpleToast.success(
                                          "Account Created Successfully!",
                                        );

                                        Navigator.pushReplacement(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const LoginScreen(),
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
                                    "Create Account",

                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                          ),
                        );
                      },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
