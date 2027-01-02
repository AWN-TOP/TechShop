import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favoris stockés localement (SharedPreferences) et synchronisés par utilisateur.
class WishlistProvider extends ChangeNotifier {
  static const _prefsKey = 'wishlist_product_ids';

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final Set<String> _ids = <String>{};
  SharedPreferences? _prefs;
  String? _uid;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _docSub;

  WishlistProvider() {
    _init();
  }

  Future<void> _init() async {
    _prefs = await SharedPreferences.getInstance();
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  Set<String> get ids => _ids;
  int get count => _ids.length;
  bool contains(String productId) => _ids.contains(productId);

  String _localKey(String uid) => '${_prefsKey}_$uid';

  Future<void> _onAuthChanged(User? user) async {
    _docSub?.cancel();
    _docSub = null;
    _uid = user?.uid;
    if (user == null) {
      if (_ids.isNotEmpty) {
        _ids.clear();
        notifyListeners();
      }
      return;
    }

    final uid = user.uid;
    _ids
      ..clear()
      ..addAll(_prefs?.getStringList(_localKey(uid)) ?? const []);
    notifyListeners();

    _docSub = _db.collection('wishlists').doc(uid).snapshots().listen((snap) {
      if (_uid != uid) return;
      final raw = (snap.data()?['productIds'] as List?) ?? const [];
      final remote = raw.map((e) => e.toString()).toSet();
      final merged = {..._ids, ...remote};
      if (merged.length != remote.length) {
        unawaited(_saveRemoteIds(uid, merged));
      }
      if (merged.length != _ids.length || !merged.containsAll(_ids)) {
        _ids
          ..clear()
          ..addAll(merged);
        _persistLocal();
        notifyListeners();
      }
    });
  }

  Future<void> toggle(String productId) async {
    if (_ids.contains(productId)) {
      _ids.remove(productId);
    } else {
      _ids.add(productId);
    }
    notifyListeners();
    await _persistLocal();
    await _saveRemoteIds(_uid, _ids);
  }

  Future<void> _persistLocal() async {
    final uid = _uid;
    if (uid == null) return;
    await _prefs?.setStringList(_localKey(uid), _ids.toList());
  }

  Future<void> _saveRemoteIds(String? uid, Set<String> ids) async {
    if (uid == null) return;
    try {
      await _db.collection('wishlists').doc(uid).set({
        'productIds': ids.toList(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {
      // Local storage remains the source of truth when offline.
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _docSub?.cancel();
    super.dispose();
  }
}
