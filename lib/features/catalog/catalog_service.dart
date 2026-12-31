import 'package:cloud_firestore/cloud_firestore.dart';

import 'models/category.dart';
import 'models/product.dart';

class CatalogService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ProductCategory>> categoriesStream() {
    return _db.collection('categories').snapshots().map((snap) {
      final list = snap.docs.map(ProductCategory.fromDoc).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Stream<List<Product>> productsStream() {
    return _db.collection('products').snapshots().map((snap) {
      final list = snap.docs.map(Product.fromDoc).toList();
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    });
  }

  Future<void> addProduct(Product product) async {
    await _db.collection('products').add(product.toMap());
  }

  Future<void> updateProduct(Product product) async {
    await _db
        .collection('products')
        .doc(product.id)
        .set(product.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection('products').doc(id).delete();
  }

  Future<void> addCategory(String name) async {
    await _db.collection('categories').add({'name': name});
  }

  Future<void> renameCategory(String id, String name) async {
    await _db.collection('categories').doc(id).update({'name': name});
  }

  Future<void> deleteCategory(String id) async {
    await _db.collection('categories').doc(id).delete();
  }
}
