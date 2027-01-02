import 'package:cloud_firestore/cloud_firestore.dart';

import '../cart/cart_provider.dart';

class Order {
  final String id;
  final String userId;
  final String userName;
  final List<CartItem> items;
  final double total;
  final String status;
  final String address;
  final String phone;
  final String city;
  final String paymentMethod;
  final String promoCode;
  final double discount;
  final double shipping;
  final DateTime? createdAt;

  const Order({
    required this.id,
    required this.userId,
    required this.userName,
    required this.items,
    required this.total,
    required this.status,
    this.address = '',
    this.phone = '',
    this.city = '',
    this.paymentMethod = '',
    this.promoCode = '',
    this.discount = 0,
    this.shipping = 0,
    required this.createdAt,
  });

  factory Order.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawItems = (data['items'] as List?) ?? [];
    return Order(
      id: doc.id,
      userId: (data['userId'] ?? '') as String,
      userName: (data['userName'] ?? '') as String,
      items: rawItems
          .map((e) => CartItem.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      total: (data['total'] as num?)?.toDouble() ?? 0,
      status: (data['status'] ?? 'en attente') as String,
      address: (data['address'] ?? '') as String,
      phone: (data['phone'] ?? '') as String,
      city: (data['city'] ?? '') as String,
      paymentMethod: (data['paymentMethod'] ?? '') as String,
      promoCode: (data['promoCode'] ?? '') as String,
      discount: (data['discount'] as num?)?.toDouble() ?? 0,
      shipping: (data['shipping'] as num?)?.toDouble() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
