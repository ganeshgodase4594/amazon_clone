import 'package:amazon_clone/models/product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  // Calculate total price for this cart item
  double get totalPrice {
    if (product.discountPercent != null && product.discountPercent! > 0) {
      return product.discountedPrice * quantity;
    }
    return product.price * quantity;
  }

  // Original price total (before discount)
  double get originalTotalPrice {
    return product.price * quantity;
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'quantity': quantity,
      'addedAt': DateTime.now().toIso8601String(),
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map, ProductModel product) {
    return CartItem(product: product, quantity: map['quantity'] ?? 1);
  }

  CartItem copyWith({ProductModel? product, int? quantity}) {
    return CartItem(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }
}
