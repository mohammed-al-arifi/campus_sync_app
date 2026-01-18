import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isLoggedIn = false;
  bool _isAdmin = false;
  String _userName = '';
  String _userEmail = '';
  String _userId = '';

  String get userId => _userId;

  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _isAdmin;
  String get userName => _userName;
  String get userEmail => _userEmail;

  AuthProvider() {
    _listenAuthState();
  }
void _listenAuthState() {
  _auth.authStateChanges().listen((user) async {
    if (user == null) {
      _isLoggedIn = false;
      _userId = '';
      _isAdmin = false;
      _userName = '';
      _userEmail = '';
      notifyListeners();
      return;
    }

    _isLoggedIn = true;
    _userId = user.uid;
    _userEmail = user.email ?? '';

    final doc = await _firestore.collection('users').doc(user.uid).get();
    final data = doc.data();

    _userName = data?['name'] ?? '';

    // Check if user is admin by querying the admins collection
    // This matches the logic in the login() method
    if (user.email != null) {
      final adminQuery = await _firestore
          .collection('admins')
          .where('email', isEqualTo: user.email!.trim())
          .limit(1)
          .get();
      
      _isAdmin = adminQuery.docs.isNotEmpty;
    } else {
      _isAdmin = false;
    }

    notifyListeners();
  });
}


  // =========================
  // REGISTER (SIGN UP)
  // =========================
Future<bool> register(String name, String email, String password) async {
  try {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = _auth.currentUser;
    if (user == null) return false;

    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'name': name.trim(),
      'email': email.trim(),
      'role': 'student',
      'createdAt': FieldValue.serverTimestamp(),
    });

    _isLoggedIn = true;
    _isAdmin = false;
    _userName = name.trim();
    _userEmail = email.trim();

    notifyListeners();
    return true;
  } on FirebaseAuthException catch (e) {
    debugPrint('Register Firebase error: ${e.code}');
    return false;
  } catch (e) {
    debugPrint('Register error: $e');
    return false;
  }
}


  // =========================
  // LOGIN
  // =========================
Future<bool> login(String email, String password, bool _) async {
  try {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = cred.user;
    if (user == null) return false;

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    final userData = userDoc.data();

    if (userData == null) {
      await _auth.signOut();
      return false;
    }

    final adminQuery = await _firestore
        .collection('admins')
        .where('email', isEqualTo: email.trim())
        .limit(1)
        .get();

debugPrint("Admins query count = ${adminQuery.docs.length}");
debugPrint("Login email = ${email.trim()}");

    final isAdminFromAdminsCollection = adminQuery.docs.isNotEmpty;

    _isLoggedIn = true;
    _isAdmin = isAdminFromAdminsCollection;
    _userEmail = userData['email'] ?? email.trim();
    _userName = userData['name'] ?? '';

    notifyListeners();
    return true;
  } catch (e) {
    debugPrint("Login error: $e");
    return false;
  }
}


  // =========================
  // UPDATE NAME
  // =========================
  Future<bool> updateName(String newName) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      await _firestore.collection('users').doc(user.uid).update({
        'name': newName.trim(),
      });

      _userName = newName.trim();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Update name error: $e');
      return false;
    }
  }

  // =========================
  // LOGOUT
  // =========================
  Future<void> logout() async {
    await _auth.signOut();

    _isLoggedIn = false;
    _isAdmin = false;
    _userName = '';
    _userEmail = '';

    notifyListeners();
  }

  // =========================
  // CHECK IF AUTH IS LOADING
  // =========================
  bool get isAuthLoading {
    // If we have a user but no email/name loaded yet, still loading
    final user = _auth.currentUser;
    if (user != null && _userEmail.isEmpty) {
      return true;
    }
    return false;
  }
}
