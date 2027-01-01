import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../cart/cart_provider.dart';
import 'order_model.dart';

class OrdersService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> placeOrder({
    required String userId,
    required String userName,
    required List<CartItem> items,
    required double total,
    String address = '',
    String phone = '',
    String city = '',
    String paymentMethod = 'CMI à la livraison',
    String promoCode = '',
    double discount = 0,
  }) async {
    await _db.collection('orders').add({
      'userId': userId,
      'userName': userName,
      'items': items.map((e) => e.toMap()).toList(),
      'total': total,
      'status': 'en attente',
      'address': address,
      'phone': phone,
      'city': city,
      'paymentMethod': paymentMethod,
      'promoCode': promoCode,
      'discount': discount,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Order>> userOrders(String userId) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) => _sorted(snap.docs.map(Order.fromDoc)));
  }

  Stream<List<Order>> allOrders() {
    return _db
        .collection('orders')
        .snapshots()
        .map((snap) => _sorted(snap.docs.map(Order.fromDoc)));
  }

  List<Order> _sorted(Iterable<Order> orders) {
    final list = orders.toList();
    list.sort((a, b) =>
        (b.createdAt ?? DateTime(2000)).compareTo(a.createdAt ?? DateTime(2000)));
    return list;
  }

  Future<void> updateStatus(String orderId, String status) async {
    await _db.collection('orders').doc(orderId).update({'status': status});
  }
}
