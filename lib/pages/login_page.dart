import 'package:flutter/material.dart';
import 'package:sdc/components/my_button.dart';
import 'package:sdc/components/my_textfield.dart';
import 'package:sdc/components/square_tile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'phone_auth_page.dart';
import '../services/auth_service.dart';
import 'home_page.dart'; // ✅ Ensure this file exists

class LoginPage extends StatefulWidget {
  final Function()? onTap;
  const LoginPage({super.key, required this.onTap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // ✅ Sign in function
  void signUserIn() async {
    // show modern loading spinner
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Container(
          color: Colors.black54,
          child: const Center(
            child: SpinKitDualRing(
              color: Colors.amber,
              size: 70.0,
            ),
          ),
        );
      },
    );

    try {
      // Try to sign in
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // Close the loader
      Navigator.pop(context);

      // Navigate to home
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
        );
      }
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context);

      // ✅ Friendly messages (no technical codes)
      String message;
      if (e.code == 'user-not-found') {
        message = 'No account found with this email. Please register first.';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password. Try again.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else {
        message = 'Something went wrong. Please try again.';
      }

      // Show error message in simple dialog
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.red.shade600,
          title: const Text(
            'Login Failed',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      );
    } catch (e) {
      Navigator.pop(context);
      // Fallback for unknown errors
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.red.shade600,
          title: const Text(
            'Error',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          content: const Text(
            'Please try again later.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white),
          ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      );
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
                horizontal: size.width * 0.03,
                vertical: size.height * 0.03,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // logo
                  Image.asset(
                    'lib/assets/images/clg_logo.png',
                    height: size.height * 0.20,
                    width: size.width * 0.60,
                  ),
                  SizedBox(height: size.height * 0.01),

                  // welcome text
                  const Text(
                    'Welcome back!',
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Sign in to continue.',
                    style: TextStyle(
                      color: Colors.grey[100],
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: size.height * 0.04),

                  // username textfield
                  MyTextField(
                    controller: emailController,
                    hintText: 'Username',
                    obscureText: false,
                  ),
                  SizedBox(height: size.height * 0.015),

                  // password textfield
                  MyTextField(
                    controller: passwordController,
                    hintText: 'Password',
                    obscureText: true,
                  ),
                  SizedBox(height: size.height * 0.015),

                  // forgot password
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: MediaQuery.of(context).size.width * 0.06,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Forgot Password?',
                          style: TextStyle(color: Colors.grey[100]),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: size.height * 0.03),

                  // sign in button
                  MyButton(
                    text: "Sign in",
                    onTap: signUserIn,
                  ),
                  SizedBox(height: size.height * 0.04),

                  // divider
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Divider(
                            thickness: 0.5,
                            color: Colors.grey[400],
                          ),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: MediaQuery.of(context).size.height * .02,
                          ),
                          child: Text(
                            'Or continue with',
                            style: TextStyle(color: Colors.grey[100]),
                          ),
                        ),
                        Expanded(
                          child: Divider(
                            thickness: 0.5,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: size.height * 0.015),

                  // google + apple + otp sign in buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Google
                      SquareTile(
                        imagePath: 'lib/assets/images/goole1.png',
                        onTap: () async {
                          // Show loading
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => Container(
                              color: Colors.black54,
                              child: const Center(
                                child: SpinKitDualRing(
                                  color: Colors.amber,
                                  size: 70.0,
                                ),
                              ),
                            ),
                          );

                          final userCredential =
                          await AuthService().signInWithGoogle();

                          Navigator.pop(context);

                          if (userCredential != null) {
                            if (mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                    builder: (context) => const HomePage()),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content:
                                Text('Google Sign-In failed. Please try again.'),
                              ),
                            );
                          }
                        },
                      ),
                      SizedBox(width: size.width * 0.06),

                      // Apple
// Inside your Row of social sign-ins (replace the old Apple tile)

                      SquareTile(
                        imagePath: 'lib/assets/images/appler.png',
                        onTap: () async {
                          // ✅ Show premium loader
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => Container(
                              color: Colors.black54,
                              child: const Center(
                                child: SpinKitDualRing(
                                  color: Colors.white,
                                  size: 70.0,
                                ),
                              ),
                            ),
                          );

                          final userCredential = await AuthService().signInWithApple();
                          Navigator.pop(context); // Close loader

                          if (userCredential != null) {
                            // ✅ Navigate to home page
                            if (mounted) {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (context) => const HomePage()),
                              );
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Apple Sign-In failed. Please try again.',
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          }
                        },
                      ),
                      SizedBox(width: size.width * 0.06),

                      // OTP
                      SquareTile(
                        imagePath: 'lib/assets/images/otp.png',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const PhoneAuthPage()),
                          );
                        },
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.04),

                  // register
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Not a member?',
                        style: TextStyle(
                          color: Colors.grey[100],
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: widget.onTap,
                        child: const Text(
                          'Register now',
                          style: TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: size.height * 0.000000001),
                    child: Column(
                      children: [
                        Image.asset(
                          'lib/assets/images/powered_by.png',
                          height: size.height * 0.08,
                          width: size.width * 0.45,
                          fit: BoxFit.contain,
                        ),
                      ],
                    ),
                  ),
                  // SizedBox(height: size.height * 0.01),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
