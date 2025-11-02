import 'dart:developer';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:amazon_clone/models/user_model.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<String?> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthError(e.code);
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  Future<String?> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
    required String mobileNumber,
    String? address,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userModel = UserModel(
        uid: result.user?.uid,
        name: name,
        email: email,
        mobileNumber: mobileNumber,
        address: address,
      );

      await _firestore
          .collection('users')
          .doc(result.user?.uid)
          .set(userModel.toMap());
      await result.user?.updateDisplayName(name);

      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthError(e.code);
    } catch (e) {
      return 'An unexpected error occurred. Please try again.';
    }
  }

  Future<String?> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        log('Google Sign-In: Starting web sign-in...');

        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');

        final UserCredential userCredential = await _auth.signInWithPopup(
          googleProvider,
        );

        print('Google Sign-In: Web sign-in successful');

        final user = userCredential.user;
        if (user != null) {
          final userDoc =
              await _firestore.collection('users').doc(user.uid).get();

          if (!userDoc.exists) {
            final userModel = UserModel(
              uid: user.uid,
              name: user.displayName ?? '',
              email: user.email ?? '',
            );
            await _firestore
                .collection('users')
                .doc(user.uid)
                .set(userModel.toMap());
          } else {}
        }

        return null;
      } else {
        // MOBILE(Android & iOS)
        log('Google Sign-In: Starting mobile sign-in...');

        final GoogleSignIn googleSignIn = GoogleSignIn(
          scopes: ['email', 'profile'],
        );

        final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

        if (googleUser == null) {
          return null;
        }

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        final UserCredential userCredential = await _auth.signInWithCredential(
          credential,
        );

        final user = userCredential.user;
        if (user != null) {
          final userDoc =
              await _firestore.collection('users').doc(user.uid).get();

          if (!userDoc.exists) {
            final userModel = UserModel(
              uid: user.uid,
              name: user.displayName ?? '',
              email: user.email ?? '',
            );
            await _firestore
                .collection('users')
                .doc(user.uid)
                .set(userModel.toMap());
          } else {}
        }

        return null;
      }
    } on FirebaseAuthException catch (e) {
      log('Google Sign-In: FirebaseAuthException - ${e.code}: ${e.message}');
      return _handleAuthError(e.code);
    } catch (e) {
      log('Google Sign-In: Error - $e');

      return 'Failed to sign in with Google: ${e.toString()}';
    }
  }

  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        final GoogleSignIn googleSignIn = GoogleSignIn();
        await googleSignIn.signOut();
      }
    } catch (e) {
      log('Error signing out from Google: $e');
    }
    await _auth.signOut();
  }

  String _handleAuthError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'weak-password':
        return 'Password is too weak. Please use a stronger password.';
      case 'network-request-failed':
        return 'Network error. Please check your connection.';
      case 'popup-closed-by-user':
        return 'Sign-in popup was closed. Please try again.';
      case 'cancelled-popup-request':
        return 'Sign-in was cancelled. Please try again.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with the same email but different sign-in credentials.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
