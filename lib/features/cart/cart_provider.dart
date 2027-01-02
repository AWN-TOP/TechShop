import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../catalog/coupon_service.dart';
import '../catalog/models/product.dart';

class CartItem {
  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  final int quantity;

  const CartItem({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.quantity,
  });

  double get subtotal => price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
        productId: productId,
        name: name,
        imageUrl: imageUrl,
        price: price,
        quantity: quantity ?? this.quantity,
      );

  Map<String, dynamic> toMap() => {
        'productId': productId,
        'name': name,
        'imageUrl': imageUrl,
        'price': price,
        'quantity': quantity,
      };

  factory CartItem.fromMap(Map<String, dynamic> map) => CartItem(
        productId: (map['productId'] ?? '') as String,
        name: (map['name'] ?? '') as String,
        imageUrl: (map['imageUrl'] ?? '') as String,
        price: (map['price'] as num?)?.toDouble() ?? 0,
        quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      );
}

class CartProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String promoAwn10 = 'AWN10';
  static const double promoAwn10Rate = 0.10;
  static const double shippingFee = 40;
  static const double freeShippingThreshold = 500;

  List<CartItem> _items = [];
  String? _promoCode;
  double _promoRate = 0;
  String? _uid;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _cartSub;

  CartProvider() {
    _authSub = _auth.authStateChanges().listen((user) {
      _cartSub?.cancel();
      _cartSub = null;
      _uid = user?.uid;
      if (user == null) {
        _items = [];
        notifyListeners();
        return;
      }
      _cartSub = _db.collection('carts').doc(user.uid).snapshots().listen((snap) {
        final raw = (snap.data()?['items'] as List?) ?? [];
        _items = raw
            .map((e) => CartItem.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList();
        notifyListeners();
      });
    });
  }

  List<CartItem> get items => _items;
  int get itemCount => _items.fold(0, (acc, item) => acc + item.quantity);
  double get total => _items.fold(0, (acc, item) => acc + item.subtotal);
  bool get isEmpty => _items.isEmpty;
  String? get promoCode => _promoCode;
  bool get hasPromo => _promoCode != null && _promoRate > 0;
  double get discount => hasPromo ? total * _promoRate : 0;
  double get shipping => _items.isEmpty || total >= freeShippingThreshold
      ? 0
      : shippingFee;
  double get remainingForFreeShipping =>
      (freeShippingThreshold - total).clamp(0, freeShippingThreshold);
  double get grandTotal => total - discount + shipping;

  Future<bool> applyPromo(String code) async {
    final normalized = code.trim().toUpperCase();
    if (normalized.isEmpty) return false;
    double? rate;
    try {
      final coupon = await CouponsService().findActive(normalized);
      if (coupon != null) rate = coupon.percent / 100;
    } catch (_) {}
    rate ??= normalized == promoAwn10 ? promoAwn10Rate : null;
    if (rate == null) return false;
    _promoCode = normalized;
    _promoRate = rate;
    notifyListeners();
    return true;
  }

  void clearPromo() {
    if (_promoCode == null) return;
    _promoCode = null;
    _promoRate = 0;
    notifyListeners();
  }

  Future<void> _save(List<CartItem> items) async {
    final uid = _uid;
    if (uid == null) return;
    await _db.collection('carts').doc(uid).set({
      'items': items.map((e) => e.toMap()).toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> addProduct(Product product, {int quantity = 1}) async {
    final list = List<CartItem>.from(_items);
    final idx = list.indexWhere((i) => i.productId == product.id);
    if (idx >= 0) {
      list[idx] = list[idx].copyWith(quantity: list[idx].quantity + quantity);
    } else {
      list.add(CartItem(
        productId: product.id,
        name: product.name,
        imageUrl: product.imageUrl,
        price: product.price,
        quantity: quantity,
      ));
    }
    await _save(list);
  }

  Future<void> updateQuantity(String productId, int quantity) async {
    final list = _items
        .map((i) => i.productId == productId ? i.copyWith(quantity: quantity) : i)
        .where((i) => i.quantity > 0)
        .toList();
    await _save(list);
  }

  Future<void> removeItem(String productId) async {
    await _save(_items.where((i) => i.productId != productId).toList());
  }

  Future<void> clear() async {
    _promoCode = null;
    _promoRate = 0;
    notifyListeners();
    await _save([]);
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _cartSub?.cancel();
    super.dispose();
  }
}
