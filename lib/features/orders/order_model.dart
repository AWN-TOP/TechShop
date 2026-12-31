import 'package:cloud_firestore/cloud_firestore.dart';

import '../cart/cart_provider.dart';

class Order {
  final String id;
  final String userId;
  final String userName;
  final List<CartItem> items;
  final double total;
  final String status;
  final DateTime? createdAt;

  const Order({
    required this.id,
    required this.userId,
    required this.userName,
    required this.items,
    required this.total,
    required this.status,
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
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
