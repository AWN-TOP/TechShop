import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String categoryId;
  final String imageUrl;
  final int stock;
  final double? oldPrice;
  final String? badge;
  final List<String> images;
  final Map<String, String> specs;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.categoryId,
    required this.imageUrl,
    required this.stock,
    this.oldPrice,
    this.badge,
    this.images = const [],
    this.specs = const {},
  });

  List<String> get galleryImages {
    final list = images.where((e) => e.trim().isNotEmpty).toList();
    if (list.isNotEmpty) return list;
    return imageUrl.trim().isEmpty ? const [] : [imageUrl];
  }

  factory Product.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawImages = (data['images'] as List?) ?? [];
    final rawSpecs = data['specs'];
    return Product(
      id: doc.id,
      name: (data['name'] ?? '') as String,
      description: (data['description'] ?? '') as String,
      price: (data['price'] as num?)?.toDouble() ?? 0,
      categoryId: (data['categoryId'] ?? '') as String,
      imageUrl: (data['imageUrl'] ?? '') as String,
      stock: (data['stock'] as num?)?.toInt() ?? 0,
      oldPrice: (data['oldPrice'] as num?)?.toDouble(),
      badge: data['badge'] as String?,
      images: rawImages
          .map((e) => e.toString())
          .where((e) => e.trim().isNotEmpty)
          .toList(),
      specs: rawSpecs is Map
          ? rawSpecs.map((k, v) => MapEntry(k.toString(), v.toString()))
          : const {},
    );
  }

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? categoryId,
    String? imageUrl,
    int? stock,
    double? oldPrice,
    String? badge,
    List<String>? images,
    Map<String, String>? specs,
    bool clearOldPrice = false,
    bool clearBadge = false,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      categoryId: categoryId ?? this.categoryId,
      imageUrl: imageUrl ?? this.imageUrl,
      stock: stock ?? this.stock,
      oldPrice: clearOldPrice ? null : (oldPrice ?? this.oldPrice),
      badge: clearBadge ? null : (badge ?? this.badge),
      images: images ?? this.images,
      specs: specs ?? this.specs,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'price': price,
        'categoryId': categoryId,
        'imageUrl': imageUrl,
        'stock': stock,
        'oldPrice': oldPrice,
        'badge': badge,
        'images': images,
        'specs': specs,
      };
}
