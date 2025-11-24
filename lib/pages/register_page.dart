import 'package:flutter/material.dart';
import 'package:sdc/components/my_button.dart';
import 'package:sdc/components/my_textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

class RegisterPage extends StatefulWidget {
  final Function()? onTap;
  const RegisterPage({super.key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmedPasswordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmedPasswordController.dispose();
    super.dispose();
  }

  // ✅ Snackbar for messages
  void showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Please use google authentication to register'
        ),
        backgroundColor: isError ? Colors.redAccent : Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ✅ Forgot Password Functionality (actually sends reset email)
  Future<void> resetPassword() async {
    if (emailController.text.trim().isEmpty) {
      showMessage("Please enter your email to reset password.", isError: true);
      return;
    }
    try {
      await FirebaseAuth.instance
          .sendPasswordResetEmail(email: emailController.text.trim());
      showMessage("Password reset link sent to your email!");
    } catch (e) {
      showMessage("Error sending reset link. Try again.", isError: true);
    }
  }


  // ✅ Sign Up method
  // 2) Update signUserUp() to send the email right after signup
  Future<void> signUserUp() async {
    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmedPasswordController.text.trim();

    if (email.isEmpty || !email.contains('@')) {
      showMessage("Please enter a valid email.", isError: true);
      setState(() => _isLoading = false);
      return;
    }

    if (password != confirmPassword) {
      showMessage("Passwords do not match.", isError: true);
      setState(() => _isLoading = false);
      return;
    }

    try {
      // ✅ Create user
      UserCredential cred = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(email: email, password: password);

      // ✅ Get the current user again
      User? user = FirebaseAuth.instance.currentUser;

      // ✅ Send verification email safely
      if (user != null) {
        await user.sendEmailVerification();
        showMessage("Verification email sent to ${user.email}");
      } else {
        showMessage("Unable to find user after registration.", isError: true);
        setState(() => _isLoading = false);
        return;
      }

      // ✅ Sign out immediately (block unverified access)
      await FirebaseAuth.instance.signOut();

      // ✅ Show success dialog
      if (mounted) {
        await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text("Verify Your Email"),
            content: const Text(
                "A verification link has been sent to your email. Please verify before logging in."),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
        );
      }

      // ✅ Clear fields
      emailController.clear();
      passwordController.clear();
      confirmedPasswordController.clear();

    } on FirebaseAuthException catch (e) {
      String error = "Registration failed: ${e.message}";
      print("🔥 FirebaseAuth Error: ${e.code} - ${e.message}");

      switch (e.code) {
        case 'email-already-in-use':
          error = 'This email is already registered.';
          break;
        case 'invalid-email':
          error = 'Please enter a valid email address.';
          break;
        case 'weak-password':
          error = 'Password must be at least 6 characters.';
          break;
        default:
          error = e.message ?? 'Unknown error occurred.';
      }

      showMessage(error, isError: true);
    } catch (e) {
      print("⚠️ Unexpected error: $e");
      showMessage("Unexpected error: $e", isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }




  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFF5F5F6),
            Color(0xFF3A425A),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.07,
                vertical: size.height * 0.03,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 🖼 Logo
                  Image.asset(
                    'lib/assets/images/sdc_logo.png',
                    height: size.height * 0.22,
                    width: size.width * 0.6,
                  ),
                  SizedBox(height: size.height * 0.02),

                  // ✨ Welcome Text
                  Text(
                    "Join REC Banda Community!",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size.width * 0.045,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: size.height * 0.02),

                  // 📧 Email Field
                  MyTextField(
                    controller: emailController,
                    hintText: 'Email Address',
                    obscureText: false,
                  ),
                  SizedBox(height: size.height * 0.02),

                  // 🔒 Password Field
                  MyTextField(
                    controller: passwordController,
                    hintText: 'Password',
                    obscureText: true,
                  ),
                  SizedBox(height: size.height * 0.015),

                  // 🔁 Confirm Password
                  MyTextField(
                    controller: confirmedPasswordController,
                    hintText: 'Confirm Password',
                    obscureText: true,
                  ),

                  // 🔹 Forgot Password
                  Padding(
                    padding:
                    EdgeInsets.only(top: size.height * 0.01, right: 8.0),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: resetPassword,
                        child: Text(
                          'Forgot Password?',
                          style: TextStyle(
                            color: Colors.grey[100],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: size.height * 0.03),

                  // 🔘 Sign Up Button
                  _isLoading
                      ? const SpinKitDualRing(
                    color: Colors.amber,
                    size: 60,
                  )
                      : MyButton(
                    text: 'Sign Up',
                    onTap: signUserUp,
                  ),
                  SizedBox(height: size.height * 0.04),

                  // 👥 Already Have Account
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already have an account?",
                        style: TextStyle(color: Colors.grey[100]),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: widget.onTap,
                        child: const Text(
                          "Login now",
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.02),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
