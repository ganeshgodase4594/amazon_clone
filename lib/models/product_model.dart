import 'package:cloud_firestore/cloud_firestore.dart';

class ProductModel {
  final String? id;
  final String name;
  final String category;
  final String description;
  final double price;
  final double? discountPercent;
  final String imageUrl;
  final String? brand;
  final double? rating;
  final int? stock;
  final DateTime createdAt;
  final String? sellerId;

  ProductModel({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    this.discountPercent,
    required this.imageUrl,
    this.brand,
    this.rating,
    this.stock,
    required this.createdAt,
    this.sellerId,
  });

  // Calculate discounted price
  double get discountedPrice {
    if (discountPercent != null && discountPercent! > 0) {
      return price - (price * discountPercent! / 100);
    }
    return price;
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'discountPercent': discountPercent ?? 0,
      'imageUrl': imageUrl,
      'brand': brand ?? '',
      'rating': rating ?? 0,
      'stock': stock ?? 0,
      'createdAt': Timestamp.fromDate(createdAt),
      'sellerId': sellerId ?? '',
    };
  }

  factory ProductModel.fromMap(String id, Map<String, dynamic> map) {
    return ProductModel(
      id: id,
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      discountPercent: (map['discountPercent'] ?? 0).toDouble(),
      imageUrl: map['imageUrl'] ?? '',
      brand: map['brand'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      stock: map['stock'] ?? 0,
      createdAt:
          map['createdAt'] != null
              ? (map['createdAt'] as Timestamp).toDate()
              : DateTime.now(),
      sellerId: map['sellerId'] ?? '',
    );
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? category,
    String? description,
    double? price,
    double? discountPercent,
    String? imageUrl,
    String? brand,
    double? rating,
    int? stock,
    DateTime? createdAt,
    String? sellerId,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      description: description ?? this.description,
      price: price ?? this.price,
      discountPercent: discountPercent ?? this.discountPercent,
      imageUrl: imageUrl ?? this.imageUrl,
      brand: brand ?? this.brand,
      rating: rating ?? this.rating,
      stock: stock ?? this.stock,
      createdAt: createdAt ?? this.createdAt,
      sellerId: sellerId ?? this.sellerId,
    );
  }
}
