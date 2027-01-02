import 'package:cloud_firestore/cloud_firestore.dart';

class StoreNotification {
  final String id;
  final String title;
  final String body;
  final String type;
  final DateTime? createdAt;
  final bool read;
  final String orderId;

  const StoreNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.read = false,
    this.orderId = '',
  });

  factory StoreNotification.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return StoreNotification(
      id: doc.id,
      title: (data['title'] ?? '') as String,
      body: (data['body'] ?? '') as String,
      type: (data['type'] ?? 'system') as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      read: (data['read'] ?? false) as bool,
      orderId: (data['orderId'] ?? '') as String,
    );
  }
}

class NotificationsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<StoreNotification>> userNotifications(String uid) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snap) => snap.docs.map(StoreNotification.fromDoc).toList());
  }

  Stream<List<StoreNotification>> announcements() {
    return _db
        .collection('announcements')
        .orderBy('createdAt', descending: true)
        .limit(30)
        .snapshots()
        .map((snap) => snap.docs.map(StoreNotification.fromDoc).toList());
  }

  Future<void> markRead(String uid, String notificationId) {
    return _db
        .collection('users')
        .doc(uid)
        .collection('notifications')
        .doc(notificationId)
        .update({'read': true});
  }

  Future<void> markAllRead(String uid, List<StoreNotification> items) {
    final batch = _db.batch();
    for (final item in items.where((item) => !item.read)) {
      batch.update(
        _db
            .collection('users')
            .doc(uid)
            .collection('notifications')
            .doc(item.id),
        {'read': true},
      );
    }
    return batch.commit();
  }

  Future<void> publishAnnouncement({
    required String title,
    required String body,
    required String type,
  }) {
    return _db.collection('announcements').add({
      'title': title.trim(),
      'body': body.trim(),
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
