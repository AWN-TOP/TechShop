import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? _user;
  String _role = 'client';
  String _phone = '';
  String _dateOfBirth = '';
  String _gender = '';
  bool _initializing = true;
  bool _profileLoading = false;
  bool _profileComplete = true;
  String? _verificationErrorKey;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _roleSub;
  Future<void>? _googleSignInInitialization;

  AuthProvider() {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  User? get user => _user;
  String get role => _role;
  String get phone => _phone;
  String get dateOfBirth => _dateOfBirth;
  String get gender => _gender;
  bool get isAdmin => _role == 'admin';
  bool get isAuthenticated => _user != null;
  bool get initializing => _initializing;
  bool get profileLoading => _profileLoading;
  bool get isGoogleUser =>
      _user?.providerData.any((info) => info.providerId == 'google.com') ??
      false;
  bool get needsProfileCompletion =>
      isAuthenticated && isGoogleUser && !_profileLoading && !_profileComplete;
  String? get verificationErrorKey => _verificationErrorKey;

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
      _phone = '';
      _dateOfBirth = '';
      _gender = '';
      _profileLoading = false;
      _profileComplete = true;
      notifyListeners();
      return;
    }

    _profileLoading = true;
    notifyListeners();
    _roleSub = _db.collection('users').doc(user.uid).snapshots().listen((snap) {
      final data = snap.data() ?? const <String, dynamic>{};
      final role = data['role'] as String? ?? 'client';
      final phone = data['phone'] as String? ?? '';
      final dateOfBirth = data['dateOfBirth'] as String? ?? '';
      final gender = data['gender'] as String? ?? '';
      final profileComplete = data['profileComplete'] == true;
      if (role != _role ||
          phone != _phone ||
          dateOfBirth != _dateOfBirth ||
          gender != _gender ||
          _profileLoading ||
          profileComplete != _profileComplete) {
        _role = role;
        _phone = phone;
        _dateOfBirth = dateOfBirth;
        _gender = gender;
        _profileLoading = false;
        _profileComplete = profileComplete;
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
    required String phone,
    required String dateOfBirth,
    required String gender,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = cred.user!;
    _verificationErrorKey = null;
    await Future.wait([
      user.updateDisplayName(name.trim()),
      _db.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'dateOfBirth': dateOfBirth.trim(),
        'gender': gender.trim(),
        'role': 'client',
        'profileComplete': true,
        'createdAt': FieldValue.serverTimestamp(),
      }),
      user.sendEmailVerification().catchError((Object error) {
        _verificationErrorKey = error is FirebaseAuthException
            ? error.code
            : 'unknown';
      }),
    ]);
  }

  Future<void> signInWithGoogle() async {
    final UserCredential credential;
    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      provider.setCustomParameters({'prompt': 'select_account'});
      credential = await _auth.signInWithPopup(provider);
    } else {
      _googleSignInInitialization ??= GoogleSignIn.instance.initialize();
      await _googleSignInInitialization;
      final googleUser = await GoogleSignIn.instance.authenticate();
      credential = await _auth.signInWithCredential(
        GoogleAuthProvider.credential(
          idToken: googleUser.authentication.idToken,
        ),
      );
    }
    final user = credential.user;
    if (user == null) return;
    final ref = _db.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({
        'name': user.displayName ?? '',
        'email': user.email ?? '',
        'phone': '',
        'dateOfBirth': '',
        'gender': '',
        'role': 'client',
        'profileComplete': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> completeGoogleProfile({
    required String name,
    required String phone,
    required String dateOfBirth,
    required String gender,
  }) async {
    final user = _user;
    if (user == null || !isGoogleUser) {
      throw FirebaseAuthException(code: 'user-not-found');
    }
    await user.updateDisplayName(name.trim());
    await _db.collection('users').doc(user.uid).set({
      'name': name.trim(),
      'phone': phone.trim(),
      'dateOfBirth': dateOfBirth.trim(),
      'gender': gender.trim(),
      'profileComplete': true,
    }, SetOptions(merge: true));
    await user.reload();
    _user = _auth.currentUser;
    notifyListeners();
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  bool get emailVerified => _user?.emailVerified ?? false;

  Future<void> sendVerificationEmail() async {
    final user = _user;
    if (user == null || user.emailVerified) return;
    _verificationErrorKey = null;
    try {
      await user.sendEmailVerification();
      notifyListeners();
    } on FirebaseAuthException catch (error) {
      _verificationErrorKey = error.code;
      notifyListeners();
      rethrow;
    } catch (_) {
      _verificationErrorKey = 'unknown';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> reloadUser() async {
    final user = _user;
    if (user == null) return;
    await user.reload();
    _user = _auth.currentUser;
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    await updateProfile(name: name);
  }

  Future<void> updateProfile({
    String? name,
    String? phone,
    String? dateOfBirth,
    String? gender,
  }) async {
    final user = _user;
    if (user == null) return;
    final updates = <String, dynamic>{};
    final trimmedName = name?.trim();
    if (trimmedName != null && trimmedName.isNotEmpty) {
      await user.updateDisplayName(trimmedName);
      updates['name'] = trimmedName;
    }
    if (phone != null) {
      updates['phone'] = phone.trim();
    }
    if (dateOfBirth != null) {
      updates['dateOfBirth'] = dateOfBirth.trim();
    }
    if (gender != null) {
      updates['gender'] = gender.trim();
    }
    if (updates.isNotEmpty) {
      await _db
          .collection('users')
          .doc(user.uid)
          .set(updates, SetOptions(merge: true));
    }
    await user.reload();
    _user = _auth.currentUser;
    notifyListeners();
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _user;
    final email = user?.email;
    if (user == null || email == null) return;
    final credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  Future<void> signOut() => _auth.signOut();

  @override
  void dispose() {
    _authSub?.cancel();
    _roleSub?.cancel();
    super.dispose();
  }
}
