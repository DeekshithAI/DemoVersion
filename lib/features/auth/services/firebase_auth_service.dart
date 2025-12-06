import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of user changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ===== EMAIL & PASSWORD =====

  Future<UserCredential?> registerWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user data to preferences
      if (credential.user != null) {
        await _saveUserDataToPreferences(credential.user!);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _getErrorMessage(e.code);
    }
  }

  Future<UserCredential?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Save user data to preferences
      if (credential.user != null) {
        await _saveUserDataToPreferences(credential.user!);
      }

      return credential;
    } on FirebaseAuthException catch (e) {
      throw _getErrorMessage(e.code);
    }
  }

  // ===== GOOGLE SIGN-IN (India) =====

  Future<UserCredential?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        throw 'Google Sign-In cancelled';
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      // Save user data to preferences
      if (userCredential.user != null) {
        await _saveUserDataToPreferences(userCredential.user!);
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _getErrorMessage(e.code);
    }
  }

  // ===== PHONE OTP (India) =====

  Future<String> verifyPhoneNumber({
    required String phoneNumber, // +919876543210 format
    required Function(String) onCodeSent,
    required Function(String) onError,
  }) async {
    String verificationId = '';

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto sign in on Android
          try {
            await _auth.signInWithCredential(credential);
          } catch (e) {
            onError('Auto sign-in failed: $e');
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          onError(_getErrorMessage(e.code));
        },
        codeSent: (String vid, int? resendToken) {
          verificationId = vid;
          onCodeSent('OTP sent to $phoneNumber');
        },
        codeAutoRetrievalTimeout: (String vid) {
          verificationId = vid;
        },
      );

      return verificationId;
    } catch (e) {
      onError(e.toString());
      rethrow;
    }
  }

  Future<UserCredential?> signInWithOTP({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      // Save user data to preferences
      if (userCredential.user != null) {
        await _saveUserDataToPreferences(userCredential.user!);
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      throw _getErrorMessage(e.code);
    }
  }

  // ===== GENERAL =====

  Future<void> _saveUserDataToPreferences(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('userName', user.displayName ?? 'User');
      await prefs.setString('email', user.email ?? '');
      await prefs.setString('phone', user.phoneNumber ?? '');
      await prefs.setString('uid', user.uid);
    } catch (e) {
      debugPrint('Error saving user data: $e');
    }
  }

  Future<void> signOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      await _auth.signOut();
      await _googleSignIn.signOut();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }

  bool isLoggedIn() => currentUser != null;

  String? getUserEmail() => currentUser?.email;

  String? getUserPhone() => currentUser?.phoneNumber;

  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'User not found';
      case 'wrong-password':
        return 'Wrong password';
      case 'invalid-email':
        return 'Invalid email';
      case 'user-disabled':
        return 'User account disabled';
      case 'too-many-requests':
        return 'Too many attempts. Try again later';
      case 'invalid-phone-number':
        return 'Invalid phone number';
      default:
        return 'Authentication failed: $code';
    }
  }
}
