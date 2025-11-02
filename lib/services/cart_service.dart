import 'dart:developer';

import 'package:amazon_clone/models/cart_model.dart';
import 'package:amazon_clone/services/product_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ProductService _productService = ProductService();

  Stream<List<CartItem>> getCartItems(String userId) {
    return _firestore
        .collection('users')
        .doc(userId)
        .collection('cart')
        .snapshots()
        .asyncMap((snapshot) async {
          List<CartItem> cartItems = [];

          for (var doc in snapshot.docs) {
            try {
              final data = doc.data();
              final productId = data['productId'] as String;
              final quantity = data['quantity'] as int? ?? 1;

              final product = await _productService.getProductById(productId);
              if (product != null) {
                cartItems.add(CartItem(product: product, quantity: quantity));
              } else {
                log('Product $productId not found, removing from cart');
                await _firestore
                    .collection('users')
                    .doc(userId)
                    .collection('cart')
                    .doc(productId)
                    .delete();
              }
            } catch (e) {
              log('Error loading cart item ${doc.id}: $e');
            }
          }

          return cartItems;
        });
  }

  Future<String?> addToCart(
    String userId,
    String productId,
    int quantity,
  ) async {
    try {
      log(
        ' CartService: Adding to cart - userId: $userId, productId: $productId, quantity: $quantity',
      );

      final docRef = _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(productId);

      await docRef.set({
        'productId': productId,
        'quantity': quantity,
        'addedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      log(
        ' CartService: Successfully saved to Firestore at path: users/$userId/cart/$productId',
      );

      final docSnapshot = await docRef.get();
      if (docSnapshot.exists) {
        log(
          ' CartService: Verified document exists with data: ${docSnapshot.data()}',
        );
      } else {
        log(' CartService: WARNING - Document does not exist after save!');
      }

      return null;
    } catch (e, stackTrace) {
      log(' CartService: Error adding to cart: $e');
      log(' CartService: Stack trace: $stackTrace');
      return 'Failed to add item to cart. Please try again.';
    }
  }

  Future<String?> updateQuantity(
    String userId,
    String productId,
    int quantity,
  ) async {
    try {
      if (quantity <= 0) {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('cart')
            .doc(productId)
            .delete();
      } else {
        await _firestore
            .collection('users')
            .doc(userId)
            .collection('cart')
            .doc(productId)
            .update({
              'quantity': quantity,
              'updatedAt': FieldValue.serverTimestamp(),
            });
      }
      return null;
    } catch (e) {
      log('Error updating cart quantity: $e');
      return 'Failed to update quantity. Please try again.';
    }
  }

  Future<String?> removeFromCart(String userId, String productId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(productId)
          .delete();
      return null;
    } catch (e) {
      log('Error removing from cart: $e');
      return 'Failed to remove item from cart. Please try again.';
    }
  }

  Future<String?> clearCart(String userId) async {
    try {
      final cartSnapshot =
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('cart')
              .get();

      final batch = _firestore.batch();
      for (var doc in cartSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      return null;
    } catch (e) {
      log('Error clearing cart: $e');
      return 'Failed to clear cart. Please try again.';
    }
  }

  Future<bool> isInCart(String userId, String productId) async {
    try {
      final doc =
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('cart')
              .doc(productId)
              .get();
      return doc.exists;
    } catch (e) {
      log('Error checking cart: $e');
      return false;
    }
  }

  Future<int> getQuantity(String userId, String productId) async {
    try {
      final doc =
          await _firestore
              .collection('users')
              .doc(userId)
              .collection('cart')
              .doc(productId)
              .get();
      if (doc.exists) {
        return doc.data()?['quantity'] as int? ?? 0;
      }
      return 0;
    } catch (e) {
      log('Error getting quantity: $e');
      return 0;
    }
  }
}
