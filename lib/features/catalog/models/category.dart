import 'package:cloud_firestore/cloud_firestore.dart';

class ProductCategory {
  final String id;
  final String name;

  const ProductCategory({required this.id, required this.name});

  factory ProductCategory.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ProductCategory(
      id: doc.id,
      name: (data['name'] ?? '') as String,
    );
  }

  Map<String, dynamic> toMap() => {'name': name};
}
