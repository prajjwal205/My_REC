import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../pages/home_page.dart'; // ✅ make sure this exists

class SquareTile extends StatefulWidget {
  final String imagePath;
  final Function()? onTap; // optional custom tap handler

  const SquareTile({
    super.key,
    required this.imagePath,
    this.onTap,
  });

  @override
  State<SquareTile> createState() => _SquareTileState();
}

class _SquareTileState extends State<SquareTile>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  bool _isLoading = false;

  void _onTapDown(TapDownDetails details) => setState(() => _scale = 0.95);
  void _onTapUp(TapUpDetails details) => setState(() => _scale = 1.0);
  void _onTapCancel() => setState(() => _scale = 1.0);

  Future<void> _handleTap() async {
    if (widget.imagePath.contains('goole1')) {
      // ✅ Show loading overlay when Google icon tapped
      setState(() => _isLoading = true);

      try {
        final userCredential = await AuthService().signInWithGoogle();
        if (userCredential != null &&
            FirebaseAuth.instance.currentUser != null) {
          // ✅ On success, navigate smoothly to HomePage
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const HomePage()),
            );
          }
        } else {
          // ❌ Failed or cancelled
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Google Sign-In failed or cancelled')),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    } else if (widget.onTap != null) {
      widget.onTap!(); // ✅ fallback for OTP / Apple buttons
    }
  }

  @override
  Widget build(BuildContext context) {
    final double size = MediaQuery.of(context).size.height * 0.08;

    return Stack(
      alignment: Alignment.center,
      children: [
        AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            child: Container(
              height: size,
              width: size,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: Colors.amber, width: 1.5),
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(2, 2),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(15),
                  splashColor: Colors.amber.withOpacity(0.3),
                  highlightColor: Colors.grey.withOpacity(0.1),
                  onTap: _handleTap,
                  child: Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: Image.asset(
                      widget.imagePath,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // ✅ Loading spinner overlay (only visible while _isLoading = true)
        if (_isLoading)
          Container(
            height: size,
            width: size,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Center(
              child: SpinKitCircle(
                color: Colors.amber,
                size: 30,
              ),
            ),
          ),
      ],
    );
  }
}
