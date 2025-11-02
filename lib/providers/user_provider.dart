import 'dart:developer';

import 'package:amazon_clone/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class UserProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  UserModel? _user;

  UserModel? get user => _user;

  bool get isLoggedIn => _user != null;

  // Stream of auth state changes
  Stream<User?> get authStateChanges =>
      FirebaseAuth.instance.authStateChanges();

  Future<void> fetchUserData(String uid) async {
    try {
      final userDoc = await _firestore.collection('users').doc(uid).get();
      if (userDoc.exists) {
        _user = UserModel.fromMap(uid, userDoc.data()!);
        notifyListeners();
      }
    } catch (e) {
      log('Error fetching user data: $e');
    }
  }

  Future<void> updateUserData(UserModel updatedUser) async {
    try {
      await _firestore
          .collection('users')
          .doc(updatedUser.uid)
          .update(updatedUser.toMap());
      _user = updatedUser;
      notifyListeners();
    } catch (e) {
      log('Error updating user data: $e');
    }
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }
}
