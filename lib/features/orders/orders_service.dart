import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../cart/cart_provider.dart';
import 'order_model.dart';

class OrdersService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<String> placeOrder({
    required String userId,
    required String userName,
    required List<CartItem> items,
    required double total,
    String address = '',
    String phone = '',
    String email = '',
    String city = '',
    String paymentMethod = 'CMI à la livraison',
    String promoCode = '',
    double discount = 0,
    double shipping = 0,
  }) async {
    final orderRef = _db.collection('orders').doc();
    await _db.runTransaction((tx) async {
      final productRefs = items
          .map((i) => _db.collection('products').doc(i.productId))
          .toList();
      final snaps = <DocumentSnapshot<Map<String, dynamic>>>[];
      for (final ref in productRefs) {
        snaps.add(await tx.get(ref));
      }
      for (var i = 0; i < items.length; i++) {
        final stock = (snaps[i].data()?['stock'] as num?)?.toInt() ?? 0;
        if (stock < items[i].quantity) {
          throw StateError('out_of_stock:${items[i].name}');
        }
      }
      for (var i = 0; i < items.length; i++) {
        final stock = (snaps[i].data()?['stock'] as num?)?.toInt() ?? 0;
        tx.update(productRefs[i], {'stock': stock - items[i].quantity});
      }
      tx.set(orderRef, {
        'userId': userId,
        'userName': userName,
        'items': items.map((e) => e.toMap()).toList(),
        'total': total,
        'status': 'en attente',
        'address': address,
        'phone': phone,
        'email': email,
        'city': city,
        'paymentMethod': paymentMethod,
        'promoCode': promoCode,
        'discount': discount,
        'shipping': shipping,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.set(
        _notificationRef(userId, '${orderRef.id}_created'),
        _notificationData(
          orderId: orderRef.id,
          title: 'Commande confirmée',
          body:
              'Votre commande #${orderRef.id.substring(0, 8).toUpperCase()} a bien été enregistrée.',
          type: paymentMethod == 'Portefeuille AWN' ? 'payment' : 'order',
        ),
      );
    });
    return orderRef.id;
  }

  Future<void> cancelOrder(String orderId) async {
    final orderRef = _db.collection('orders').doc(orderId);
    await _db.runTransaction((tx) async {
      final orderSnap = await tx.get(orderRef);
      final orderData = orderSnap.data();
      if (orderData == null || orderData['status'] != 'en attente') {
        throw StateError('cancel_not_allowed');
      }
      final items = (orderData['items'] as List<dynamic>? ?? [])
          .map((e) => CartItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList();
      final refs = items
          .map((i) => _db.collection('products').doc(i.productId))
          .toList();
      final snaps = <DocumentSnapshot<Map<String, dynamic>>>[];
      for (final ref in refs) {
        snaps.add(await tx.get(ref));
      }
      tx.update(orderRef, {'status': 'annulée'});
      final uid = orderData['userId'] as String? ?? '';
      if (uid.isNotEmpty) {
        tx.set(
          _notificationRef(uid, '${orderId}_cancelled'),
          _notificationData(
            orderId: orderId,
            title: 'Commande annulée',
            body:
                'Votre commande #${orderId.substring(0, 8).toUpperCase()} a été annulée.',
            type: orderData['paymentMethod'] == 'Portefeuille AWN'
                ? 'payment'
                : 'order',
          ),
        );
      }
      for (var i = 0; i < items.length; i++) {
        final data = snaps[i].data();
        if (data == null) continue;
        final current = (data['stock'] as num?)?.toInt() ?? 0;
        tx.update(refs[i], {'stock': current + items[i].quantity});
      }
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
    list.sort(
      (a, b) => (b.createdAt ?? DateTime(2000)).compareTo(
        a.createdAt ?? DateTime(2000),
      ),
    );
    return list;
  }

  Future<void> updateStatus(String orderId, String status) async {
    final orderRef = _db.collection('orders').doc(orderId);
    final snap = await orderRef.get();
    final data = snap.data();
    final uid = data?['userId'] as String? ?? '';
    final batch = _db.batch();
    batch.update(orderRef, {'status': status});
    if (uid.isNotEmpty && data?['status'] != status) {
      final notificationRef = _db
          .collection('users')
          .doc(uid)
          .collection('notifications')
          .doc();
      batch.set(
        notificationRef,
        _notificationData(
          orderId: orderId,
          title: 'Mise à jour de votre commande',
          body:
              'Votre commande #${orderId.substring(0, 8).toUpperCase()} est maintenant : $status.',
          type: data?['paymentMethod'] == 'Portefeuille AWN'
              ? 'payment'
              : 'order',
        ),
      );
    }
    await batch.commit();
  }

  DocumentReference<Map<String, dynamic>> _notificationRef(
    String uid,
    String id,
  ) {
    return _db.collection('users').doc(uid).collection('notifications').doc(id);
  }

  Map<String, dynamic> _notificationData({
    required String orderId,
    required String title,
    required String body,
    required String type,
  }) {
    return {
      'orderId': orderId,
      'title': title,
      'body': body,
      'type': type,
      'read': false,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
