import 'dart:developer';

import 'package:amazon_clone/models/product_model.dart';
import 'package:amazon_clone/services/product_service.dart';
import 'package:flutter/foundation.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService = ProductService();
  List<ProductModel> _products = [];
  List<ProductModel> _categoryProducts = [];
  bool _isLoading = false;

  List<ProductModel> get products => _products;
  List<ProductModel> get categoryProducts => _categoryProducts;
  bool get isLoading => _isLoading;

  // Load all products
  void loadAllProducts() {
    _productService.getAllProducts().listen((products) {
      _products = products;
      notifyListeners();
    });
  }

  // Load products by category
  void loadProductsByCategory(String category) {
    _productService.getProductsByCategory(category).listen((products) {
      _categoryProducts = products;
      notifyListeners();
    });
  }

  // Add product
  Future<String?> addProduct(ProductModel product) async {
    _setLoading(true);
    final error = await _productService.addProduct(product);
    _setLoading(false);
    if (error == null) {
      notifyListeners();
    }
    return error;
  }

  // Upload image
  Future<String?> uploadImage(String imagePath, String fileName) async {
    return await _productService.uploadImage(imagePath, fileName);
  }

  // Upload image from bytes (for web compatibility)
  Future<String?> uploadImageBytes(List<int> bytes, String fileName) async {
    return await _productService.uploadImageBytes(bytes, fileName);
  }

  // Delete product
  Future<String?> deleteProduct(String productId) async {
    _setLoading(true);
    final error = await _productService.deleteProduct(productId);
    _setLoading(false);
    if (error == null) {
      _products.removeWhere((product) => product.id == productId);
      notifyListeners();
    }
    return error;
  }

  // Update product
  Future<String?> updateProduct(ProductModel product) async {
    _setLoading(true);
    final error = await _productService.updateProduct(product);
    _setLoading(false);
    if (error == null) {
      notifyListeners();
    }
    return error;
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearCategoryProducts() {
    _categoryProducts = [];
    notifyListeners();
  }

  // Stream getter for category products
  Stream<List<ProductModel>> getProductsByCategoryStream(String category) {
    log(
      ' ProductProvider.getProductsByCategoryStream: Called with category: "$category"',
    );
    try {
      final stream = _productService.getProductsByCategory(category);
      log(' ProductProvider: Stream created successfully');
      return stream;
    } catch (e, stackTrace) {
      log(' ProductProvider: Error creating stream: $e');
      log(' Stack trace: $stackTrace');
      rethrow;
    }
  }
}
