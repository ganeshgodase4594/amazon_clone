import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:amazon_clone/models/product_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String?> addProduct(ProductModel product) async {
    try {
      await _firestore.collection('products').add(product.toMap());
      return null;
    } catch (e) {
      log('Error adding product: $e');
      return 'Failed to add product. Please try again.';
    }
  }

  Stream<List<ProductModel>> getAllProducts() {
    return _firestore
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.id, doc.data()))
              .toList();
        });
  }

  Stream<List<ProductModel>> getProductsByCategory(String category) {
    log(
      ' ProductService.getProductsByCategory: Starting query for category: "$category"',
    );

    try {
      final query = _firestore
          .collection('products')
          .where('category', isEqualTo: category);

      log(' ProductService: Query created successfully (without orderBy)');

      return query
          .snapshots()
          .map((snapshot) {
            log(
              ' ProductService: Received ${snapshot.docs.length} documents from Firestore',
            );

            try {
              final products =
                  snapshot.docs.map((doc) {
                    try {
                      return ProductModel.fromMap(doc.id, doc.data());
                    } catch (e) {
                      log(' Document data: ${doc.data()}');
                      rethrow;
                    }
                  }).toList();

              log(
                ' ProductService: Successfully converted ${products.length} products',
              );

              products.sort((a, b) => b.createdAt.compareTo(a.createdAt));
              log(' ProductService: Products sorted by createdAt (descending)');
              return products;
            } catch (e) {
              log(' ProductService: Error in map function: $e');

              rethrow;
            }
          })
          .handleError((error, stackTrace) {
            log(' ProductService: Stream error handler caught: $error');

            throw error;
          });
    } catch (e) {
      log(' ProductService: Error creating query: $e');

      rethrow;
    }
  }

  Future<ProductModel?> getProductById(String id) async {
    try {
      final doc = await _firestore.collection('products').doc(id).get();
      if (doc.exists) {
        return ProductModel.fromMap(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      log('Error getting product: $e');
      return null;
    }
  }

  Future<String?> uploadImage(String imagePath, String fileName) async {
    try {
      final Reference ref = _storage.ref().child('product_images/$fileName');

      if (kIsWeb) {
        try {
          final file = File(imagePath);
          if (await file.exists()) {
            final bytes = await file.readAsBytes();
            final UploadTask uploadTask = ref.putData(bytes);
            final TaskSnapshot snapshot = await uploadTask;
            final String downloadUrl = await snapshot.ref.getDownloadURL();
            return downloadUrl;
          }
        } catch (e) {
          log('File read error on web, trying alternative: $e');
        }
        try {
          final client = HttpClient();
          final request = await client.getUrl(Uri.parse(imagePath));
          final response = await request.close();
          final List<int> bytes = [];
          await for (final chunk in response) {
            bytes.addAll(chunk);
          }
          client.close();
          final uint8List = Uint8List.fromList(bytes);
          final UploadTask uploadTask = ref.putData(uint8List);
          final TaskSnapshot snapshot = await uploadTask;
          final String downloadUrl = await snapshot.ref.getDownloadURL();
          return downloadUrl;
        } catch (e) {
          log('URL fetch error on web: $e');

          final file = File(imagePath);
          final UploadTask uploadTask = ref.putFile(file);
          final TaskSnapshot snapshot = await uploadTask;
          final String downloadUrl = await snapshot.ref.getDownloadURL();
          return downloadUrl;
        }
      } else {
        File imageFile = File(imagePath);
        final UploadTask uploadTask = ref.putFile(imageFile);
        final TaskSnapshot snapshot = await uploadTask;
        final String downloadUrl = await snapshot.ref.getDownloadURL();
        return downloadUrl;
      }
    } catch (e) {
      log('Error uploading image: $e');

      return null;
    }
  }

  Future<String?> uploadImageBytes(List<int> bytes, String fileName) async {
    try {
      final Reference ref = _storage.ref().child('product_images/$fileName');
      final UploadTask uploadTask = ref.putData(Uint8List.fromList(bytes));
      final TaskSnapshot snapshot = await uploadTask;
      final String downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      log('Error uploading image bytes: $e');
      return null;
    }
  }

  Future<String?> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
      return null;
    } catch (e) {
      log('Error deleting product: $e');
      return 'Failed to delete product. Please try again.';
    }
  }

  Future<String?> updateProduct(ProductModel product) async {
    try {
      await _firestore
          .collection('products')
          .doc(product.id)
          .update(product.toMap());
      return null;
    } catch (e) {
      log('Error updating product: $e');
      return 'Failed to update product. Please try again.';
    }
  }
}
