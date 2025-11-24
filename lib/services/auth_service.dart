import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // -------------------- GOOGLE SIGN-IN --------------------
  Future<UserCredential?> signInWithGoogle() async {
    try {
      // 🌐 WEB LOGIN (Chrome)
      if (kIsWeb) {
        GoogleAuthProvider provider = GoogleAuthProvider();
        provider.setCustomParameters({'prompt': 'select_account'});

        final credential = await _auth.signInWithPopup(provider);

        final user = credential.user;
        if (user != null) {
          await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
            "email": user.email,
            "name": user.displayName ?? "",
            "role": "user",
          }, SetOptions(merge: true));
        }

        return credential;
      }

      // 📱 ANDROID / iOS LOGIN (your existing code)
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null;

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
          "email": user.email,
          "name": user.displayName ?? "",
          "role": "user",
        }, SetOptions(merge: true));
      }

      return userCredential;

    } catch (e) {
      debugPrint("❌ Google Sign-In Error: $e");
      return null;
    }
  }

  // -------------------- APPLE SIGN-IN --------------------
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<UserCredential?> signInWithApple() async {
    try {
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      final oauthCredential = OAuthProvider("apple.com").credential(
        idToken: appleCredential.identityToken,
        rawNonce: rawNonce,
      );

      final userCredential = await _auth.signInWithCredential(oauthCredential);
      debugPrint("🍎 Apple Sign-In success for ${userCredential.user?.email}");
      return userCredential;
    } catch (e) {
      debugPrint("❌ Apple Sign-In Error: $e");
      return null;
    }
  }

  // -------------------- PHONE AUTH --------------------
  Future<void> sendOtp({
    required BuildContext context,
    required String phoneNumber,
    required Function(String verificationId, int? resendToken) onCodeSent,
    required Function(FirebaseAuthException e) onVerificationFailed,
    VoidCallback? onVerificationCompleted,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) {
          if (onVerificationCompleted != null) {
            onVerificationCompleted();
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          onVerificationFailed(e);
        },
        codeSent: (String verificationId, int? resendToken) {
          onCodeSent(verificationId, resendToken);
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } on FirebaseAuthException catch (e) {
      onVerificationFailed(e);
    }
  }

  Future<UserCredential?> verifyOtp({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user != null) {
        await FirebaseFirestore.instance.collection("users").doc(user.uid).set({
          "phone": user.phoneNumber,
          "role": "user",
        }, SetOptions(merge: true));
      }

      return userCredential;
    } catch (e) {
      debugPrint("OTP Error: $e");
      return null;
    }
  }

  // -------------------- SIGN OUT --------------------
  Future<void> signOut() async {
    try {
      await _auth.signOut();

      try {
        await _googleSignIn.disconnect();
        debugPrint("✅ Google disconnected.");
      } catch (_) {}

      debugPrint("🔒 Signed out successfully.");
    } catch (e) {
      debugPrint("❌ Sign out error");
    }
  }
}
