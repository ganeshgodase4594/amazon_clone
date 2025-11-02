import 'dart:async';
import 'dart:developer';

import 'package:amazon_clone/models/cart_model.dart';
import 'package:amazon_clone/models/product_model.dart';
import 'package:amazon_clone/services/cart_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class CartProvider extends ChangeNotifier {
  final CartService _cartService = CartService();
  final List<CartItem> _cartItems = [];
  Stream<List<CartItem>>? _cartStream;
  StreamSubscription<List<CartItem>>? _cartSubscription;
  String? _currentUserId;

  List<CartItem> get cartItems => _cartItems;

  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  int get uniqueItemCount => _cartItems.length;

  // Calculate total price (with discounts)
  double get totalPrice {
    return _cartItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  // Calculate original total (before discounts)
  double get originalTotalPrice {
    return _cartItems.fold(0.0, (sum, item) => sum + item.originalTotalPrice);
  }

  // Calculate total savings
  double get totalSavings {
    return originalTotalPrice - totalPrice;
  }

  // Load cart for current user from Firestore
  Future<void> loadCart(String userId) async {
    log(' CartProvider: loadCart called for userId: $userId');

    if (_currentUserId == userId && _cartStream != null) {
      return;
    }

    _currentUserId = userId;

    // Cancel previous stream subscription if exists
    if (_cartSubscription != null) {
      try {
        await _cartSubscription!.cancel();
      } catch (e) {}
      _cartSubscription = null;
    }

    _cartStream = _cartService.getCartItems(userId);

    _cartSubscription = _cartStream!.listen(
      (items) {
        _cartItems.clear();
        _cartItems.addAll(items);
        notifyListeners();

        if (items.isNotEmpty) {
          log(
            'CartProvider: Cart items: ${items.map((item) => '${item.product.name} (qty: ${item.quantity})').join(', ')}',
          );
        }
      },
      onError: (error, stackTrace) {
        log('CartProvider: Error loading cart: $error');
      },
      cancelOnError: false,
    );
  }

  // Clear cart (called on logout)
  Future<void> clearCartState() async {
    if (_cartSubscription != null) {
      await _cartSubscription!.cancel();
      _cartSubscription = null;
    }
    _cartStream = null;
    _cartItems.clear();
    _currentUserId = null;
    notifyListeners();
  }

  // Add product to cart (saves to Firestore)
  Future<void> addToCart(ProductModel product, {int quantity = 1}) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      log('CartProvider: Cannot add to cart - user not logged in');
      return;
    }

    if (_currentUserId != userId || _cartStream == null) {
      log(' CartProvider: Cart not loaded yet, loading now...');
      loadCart(userId);
      await Future.delayed(const Duration(milliseconds: 100));
    }

    log(' CartProvider: Adding ${product.name} (id: ${product.id}) to cart');

    // Get current quantity if item exists
    final currentQuantity = await _cartService.getQuantity(userId, product.id!);
    log('CartProvider: Current quantity in Firestore: $currentQuantity');
    final newQuantity = currentQuantity + quantity;
    log('CartProvider: New quantity will be: $newQuantity');

    // Save to Firestore
    final error = await _cartService.addToCart(
      userId,
      product.id!,
      newQuantity,
    );
    if (error != null) {
    } else {
      log(
        ' CartProvider: Successfully saved ${product.name} to Firestore. Quantity: $newQuantity',
      );
    }
  }

  // Remove product from cart (saves to Firestore)
  Future<void> removeFromCart(String productId) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      log(' Cart: Cannot remove from cart - user not logged in');
      return;
    }

    final error = await _cartService.removeFromCart(userId, productId);
    if (error != null) {
      log(' Cart: Error removing from cart: $error');
    } else {
      log(' Cart: Removed product $productId from cart');
    }
  }

  // Update quantity (saves to Firestore)
  Future<void> updateQuantity(String productId, int quantity) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      log(' Cart: Cannot update quantity - user not logged in');
      return;
    }

    if (quantity <= 0) {
      await removeFromCart(productId);
      return;
    }

    final error = await _cartService.updateQuantity(
      userId,
      productId,
      quantity,
    );
    if (error != null) {
      log(' Cart: Error updating quantity: $error');
    } else {
      log(' Cart: Updated quantity for $productId to $quantity');
    }
  }

  // Increase quantity by 1 (saves to Firestore)
  Future<void> increaseQuantity(String productId) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      log(' Cart: Cannot increase quantity - user not logged in');
      return;
    }

    final currentQuantity = await _cartService.getQuantity(userId, productId);
    await updateQuantity(productId, currentQuantity + 1);
  }

  // Decrease quantity by 1 (saves to Firestore)
  Future<void> decreaseQuantity(String productId) async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      log(' Cart: Cannot decrease quantity - user not logged in');
      return;
    }

    final currentQuantity = await _cartService.getQuantity(userId, productId);
    if (currentQuantity > 1) {
      await updateQuantity(productId, currentQuantity - 1);
    } else {
      await removeFromCart(productId);
    }
  }

  // Clear entire cart (saves to Firestore)
  Future<void> clearCart() async {
    final userId = FirebaseAuth.instance.currentUser?.uid;
    if (userId == null) {
      log(' Cart: Cannot clear cart - user not logged in');
      return;
    }

    final error = await _cartService.clearCart(userId);
    if (error != null) {
      log(' Cart: Error clearing cart: $error');
    } else {
      log(' Cart: Cart cleared');
    }
  }

  // Check if product is in cart
  bool isInCart(String productId) {
    return _cartItems.any((item) => item.product.id == productId);
  }

  // Get quantity of a product in cart
  int getQuantity(String productId) {
    final item = _cartItems.firstWhere(
      (item) => item.product.id == productId,
      orElse:
          () => CartItem(
            product: ProductModel(
              id: '',
              name: '',
              category: '',
              description: '',
              price: 0,
              imageUrl: '',
              createdAt: DateTime.now(),
            ),
          ),
    );
    return item.product.id == productId ? item.quantity : 0;
  }
}
