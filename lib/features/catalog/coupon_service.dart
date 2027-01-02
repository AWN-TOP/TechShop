import 'package:cloud_firestore/cloud_firestore.dart';

class Coupon {
  final String code;
  final double percent;
  final bool active;

  const Coupon({
    required this.code,
    required this.percent,
    required this.active,
  });

  factory Coupon.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Coupon(
      code: (data['code'] ?? doc.id) as String,
      percent: (data['percent'] as num?)?.toDouble() ?? 0,
      active: (data['active'] ?? true) as bool,
    );
  }

  Map<String, dynamic> toMap() => {
        'code': code,
        'percent': percent,
        'active': active,
      };
}

class CouponsService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<Coupon>> couponsStream() {
    return _db.collection('coupons').snapshots().map((snap) {
      final list = snap.docs.map(Coupon.fromDoc).toList();
      list.sort((a, b) => a.code.compareTo(b.code));
      return list;
    });
  }

  Future<Coupon?> findActive(String code) async {
    final doc = await _db.collection('coupons').doc(code.toUpperCase()).get();
    if (!doc.exists) return null;
    final coupon = Coupon.fromDoc(doc);
    if (!coupon.active || coupon.percent <= 0 || coupon.percent > 100) {
      return null;
    }
    return coupon;
  }

  Future<void> save(Coupon coupon) async {
    final code = coupon.code.trim().toUpperCase();
    await _db.collection('coupons').doc(code).set({
      'code': code,
      'percent': coupon.percent,
      'active': coupon.active,
    });
  }

  Future<void> delete(String code) async {
    await _db.collection('coupons').doc(code.toUpperCase()).delete();
  }
}
