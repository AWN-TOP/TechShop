import 'package:cloud_firestore/cloud_firestore.dart';

class WalletTransaction {
  final String label;
  final double amount;
  final DateTime? createdAt;

  const WalletTransaction({
    required this.label,
    required this.amount,
    required this.createdAt,
  });
}

class WalletData {
  final double balance;
  final List<WalletTransaction> transactions;

  const WalletData({required this.balance, required this.transactions});
}

class WalletService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<WalletData> walletStream(String uid) {
    return _db.collection('wallets').doc(uid).snapshots().map((snap) {
      final data = snap.data() ?? {};
      final raw = (data['transactions'] as List?) ?? const [];
      final list = raw.map((e) {
        final map = Map<String, dynamic>.from(e as Map);
        return WalletTransaction(
          label: (map['label'] ?? '').toString(),
          amount: (map['amount'] as num?)?.toDouble() ?? 0,
          createdAt: (map['createdAt'] as Timestamp?)?.toDate(),
        );
      }).toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)));
      return WalletData(
        balance: (data['balance'] as num?)?.toDouble() ?? 0,
        transactions: list,
      );
    });
  }

  Future<bool> debit(String uid, double amount, String label) async {
    final ref = _db.collection('wallets').doc(uid);
    return _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data() ?? {};
      final balance = (data['balance'] as num?)?.toDouble() ?? 0;
      if (balance < amount) return false;
      final raw = (data['transactions'] as List?) ?? const [];
      final list = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      list.add({
        'label': label,
        'amount': -amount,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.set(ref, {
        'balance': balance - amount,
        'transactions': list,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return true;
    });
  }

  Future<void> topUp(String uid, double amount) async {
    final ref = _db.collection('wallets').doc(uid);
    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final data = snap.data() ?? {};
      final balance = (data['balance'] as num?)?.toDouble() ?? 0;
      final raw = (data['transactions'] as List?) ?? const [];
      final list = raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      list.add({
        'label': 'topup',
        'amount': amount,
        'createdAt': FieldValue.serverTimestamp(),
      });
      tx.set(ref, {
        'balance': balance + amount,
        'transactions': list,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
