// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../utils/error_handler.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../services/firebase_service.dart';

class AuthService {
  static FirebaseAuth? get _auth {
    if (!FirebaseService.isInitialized) return null;
    try {
      return FirebaseAuth.instance;
    } catch (e) {
      debugPrint('[NEXORA Auth] FirebaseAuth.instance access notice: $e');
      return null;
    }
  }

  static User? get currentUser => _auth?.currentUser;

  /// Stream of authentication state changes.
  static Stream<User?> get authStateChanges {
    final auth = _auth;
    if (auth == null) return const Stream.empty();
    return auth.authStateChanges();
  }

  static bool isGuest() {
    final user = currentUser;
    return user != null && user.isAnonymous;
  }

  static Future<bool> isAdmin() async {
    final user = currentUser;
    if (user == null) return false;
    final idTokenResult = await user.getIdTokenResult();
    return idTokenResult.claims != null && idTokenResult.claims!['admin'] == true;
  }

  // Email sign‑in
  static Future<UserCredential?> signInWithEmail(String email, String password) async {
    final auth = _auth;
    if (auth == null) return null;
    return await ErrorHandler.handle<UserCredential?>(
      () async => await auth.signInWithEmailAndPassword(email: email.trim(), password: password),
      context: 'Email sign-in',
      fallback: null,
    );
  }

  // Email registration
  static Future<UserCredential?> registerWithEmail(String email, String password) async {
    final auth = _auth;
    if (auth == null) return null;
    return await ErrorHandler.handle<UserCredential?>(
      () async => await auth.createUserWithEmailAndPassword(email: email.trim(), password: password),
      context: 'Email registration',
      fallback: null,
    );
  }

  // Google sign‑in (web & mobile)
  static Future<UserCredential?> signInWithGoogle() async {
    final auth = _auth;
    if (auth == null) return null;
    return await ErrorHandler.handle<UserCredential?>(
      () async {
        final provider = GoogleAuthProvider();
        return kIsWeb ? await auth.signInWithPopup(provider) : await auth.signInWithProvider(provider);
      },
      context: 'Google sign-in',
      fallback: null,
    );
  }

  // Apple sign‑in (web & mobile)
  static Future<UserCredential?> signInWithApple() async {
    final auth = _auth;
    if (auth == null) return null;
    return await ErrorHandler.handle<UserCredential?>(
      () async {
        final provider = AppleAuthProvider();
        return kIsWeb ? await auth.signInWithPopup(provider) : await auth.signInWithProvider(provider);
      },
      context: 'Apple sign-in',
      fallback: null,
    );
  }

  // Username check
  static Future<bool?> isUsernameTaken(String username) async {
    final clean = username.trim().toLowerCase();
    if (clean.isEmpty || !FirebaseService.isInitialized) return false;
    return await ErrorHandler.handle<bool>(
      () async {
        final snap = await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: clean)
            .limit(1)
            .get();
        return snap.docs.isNotEmpty;
      },
      context: 'Username check',
      fallback: false,
    );
  }

  // Password reset
  static Future<bool?> sendPasswordResetEmail(String email) async {
    final auth = _auth;
    if (auth == null) return null;
    return await ErrorHandler.handle<bool>(
      () async {
        await auth.sendPasswordResetEmail(email: email.trim());
        return true;
      },
      context: 'Password reset',
      fallback: null,
    );
  }

  // Email verification
  static Future<bool?> sendEmailVerification() async {
    final auth = _auth;
    if (auth == null) return null;
    return await ErrorHandler.handle<bool>(
      () async {
        final user = auth.currentUser;
        if (user != null && !user.emailVerified) {
          await user.sendEmailVerification();
          return true;
        }
        return false;
      },
      context: 'Email verification',
      fallback: null,
    );
  }

  // Email verified status
  static Future<bool?> isEmailVerified() async {
    final auth = _auth;
    if (auth == null) return false;
    return await ErrorHandler.handle<bool>(
      () async {
        final user = auth.currentUser;
        if (user != null) {
          await user.reload();
          return auth.currentUser?.emailVerified ?? false;
        }
        return false;
      },
      context: 'Check email verification',
      fallback: false,
    );
  }

  // Phone verification
  static Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required Function(PhoneAuthCredential) onVerificationCompleted,
    required Function(FirebaseAuthException) onVerificationFailed,
    required Function(String, int?) onCodeSent,
    required Function(String) onCodeAutoRetrievalTimeout,
  }) async {
    final auth = _auth;
    if (auth == null) return;
    await ErrorHandler.handle<void>(
      () async {
        await auth.verifyPhoneNumber(
          phoneNumber: phoneNumber.trim(),
          verificationCompleted: onVerificationCompleted,
          verificationFailed: onVerificationFailed,
          codeSent: onCodeSent,
          codeAutoRetrievalTimeout: onCodeAutoRetrievalTimeout,
        );
      },
      context: 'Phone verification',
      fallback: null,
    );
  }

  // OTP verification
  static Future<UserCredential?> verifyOtp(String verificationId, String smsCode) async {
    final auth = _auth;
    if (auth == null) return null;
    return await ErrorHandler.handle<UserCredential?>(
      () async {
        final cred = PhoneAuthProvider.credential(verificationId: verificationId, smsCode: smsCode.trim());
        return await auth.signInWithCredential(cred);
      },
      context: 'OTP verification',
      fallback: null,
    );
  }

  // Delete account + cleanup
  static Future<bool?> deleteAccount() async {
    return await ErrorHandler.handle<bool>(
      () async {
        final auth = _auth;
        if (auth == null) return false;
        final user = auth.currentUser;
        if (user == null) return false;
        final uid = user.uid;
        // Firestore sub‑collections
        final userDoc = FirebaseFirestore.instance.collection('users').doc(uid);
        const subCollections = ['tutorials', 'settings', 'files'];
        for (final coll in subCollections) {
          final snap = await userDoc.collection(coll).get();
          for (final doc in snap.docs) {
            await doc.reference.delete();
          }
        }
        // Storage folder
        final storage = FirebaseStorage.instance;
        final listResult = await storage.ref('users/$uid').listAll();
        for (final item in listResult.items) {
          await item.delete();
        }
        for (final prefix in listResult.prefixes) {
          final sub = await prefix.listAll();
          for (final item in sub.items) {
            await item.delete();
          }
        }
        // Delete auth user
        await user.delete();
        return true;
      },
      context: 'Delete account',
      fallback: false,
    );
  }

  // Sign out
  static Future<void> signOut() async {
    final auth = _auth;
    if (auth == null) return;
    await ErrorHandler.handle<void>(
      () async => await auth.signOut(),
      context: 'Sign out',
      fallback: null,
    );
  }
}
