import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? _user;
  String _role = 'client';
  bool _initializing = true;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _roleSub;

  AuthProvider() {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  User? get user => _user;
  String get role => _role;
  bool get isAdmin => _role == 'admin';
  bool get isAuthenticated => _user != null;
  bool get initializing => _initializing;

  String get displayName {
    final name = _user?.displayName;
    if (name != null && name.trim().isNotEmpty) return name;
    final email = _user?.email ?? '';
    return email.isEmpty ? 'Utilisateur' : email.split('@').first;
  }

  Future<void> _onAuthChanged(User? user) async {
    _user = user;
    _roleSub?.cancel();
    _roleSub = null;
    _initializing = false;

    if (user == null) {
      _role = 'client';
      notifyListeners();
      return;
    }

    notifyListeners();
    _roleSub = _db.collection('users').doc(user.uid).snapshots().listen((snap) {
      final role = snap.data()?['role'] as String?;
      if (role != null && role != _role) {
        _role = role;
        notifyListeners();
      }
    });
  }

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    await user.updateDisplayName(name.trim());
    await _db.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'role': 'client',
      'createdAt': FieldValue.serverTimestamp(),
    });
    await user.reload();
    await _onAuthChanged(_auth.currentUser);
  }

  Future<void> updateName(String name) async {
    final user = _user;
    if (user == null) return;
    await user.updateDisplayName(name.trim());
    await _db.collection('users').doc(user.uid).update({'name': name.trim()});
    await user.reload();
    _user = _auth.currentUser;
    notifyListeners();
  }

  Future<void> signOut() => _auth.signOut();

  @override
  void dispose() {
    _authSub?.cancel();
    _roleSub?.cancel();
    super.dispose();
  }
}
