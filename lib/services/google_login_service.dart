import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleLoginService {
  static Future<User?> signIn() async {
    try {
      if (kIsWeb) {
        // WEB LOGIN
        GoogleAuthProvider provider = GoogleAuthProvider();
        provider.setCustomParameters({'prompt': 'select_account'});

        UserCredential userCredential =
        await FirebaseAuth.instance.signInWithPopup(provider);

        return userCredential.user;
      } else {
        // ANDROID / IOS LOGIN
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) return null;

        final googleAuth = await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        UserCredential userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);

        return userCredential.user;
      }
    } catch (e) {
      print("❌ Google Sign-In error: $e");
      return null;
    }
  }
}
