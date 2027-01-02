import 'package:cloud_firestore/cloud_firestore.dart';

class ReturnRequest {
  final String id;
  final String userId;
  final String userName;
  final String orderId;
  final String productName;
  final String reason;
  final String status;
  final DateTime? createdAt;

  const ReturnRequest({
    required this.id,
    required this.userId,
    required this.userName,
    required this.orderId,
    required this.productName,
    required this.reason,
    required this.status,
    required this.createdAt,
  });

  factory ReturnRequest.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ReturnRequest(
      id: doc.id,
      userId: (data['userId'] ?? '') as String,
      userName: (data['userName'] ?? '') as String,
      orderId: (data['orderId'] ?? '') as String,
      productName: (data['productName'] ?? '') as String,
      reason: (data['reason'] ?? '') as String,
      status: (data['status'] ?? 'en attente') as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

class ReturnsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> submit({
    required String userId,
    required String userName,
    required String orderId,
    required String productName,
    required String reason,
  }) async {
    await _db.collection('returns').add({
      'userId': userId,
      'userName': userName,
      'orderId': orderId,
      'productName': productName,
      'reason': reason,
      'status': 'en attente',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<ReturnRequest>> allReturns() {
    return _db.collection('returns').snapshots().map((snap) {
      final list = snap.docs.map(ReturnRequest.fromDoc).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(2000))
          .compareTo(a.createdAt ?? DateTime(2000)));
      return list;
    });
  }

  Future<void> updateStatus(String id, String status) async {
    await _db.collection('returns').doc(id).update({'status': status});
  }

  Stream<List<ReturnRequest>> userReturns(String userId) {
    return _db
        .collection('returns')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(ReturnRequest.fromDoc).toList();
      list.sort((a, b) => (b.createdAt ?? DateTime(2000))
          .compareTo(a.createdAt ?? DateTime(2000)));
      return list;
    });
  }
}
