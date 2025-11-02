import 'dart:developer';
import 'package:amazon_clone/models/product_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // List of matching ProductModel items
  Future<List<ProductModel>> searchProducts(
    String searchQuery, {
    String? category,
  }) async {
    log(' SearchService: Searching for "$searchQuery"');
    if (category != null) {
      log(' SearchService: Filtering by category: $category');
    }

    try {
      Query query = _firestore.collection('products');

      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      final QuerySnapshot snapshot = await query.get();
      log(
        ' SearchService: Fetched ${snapshot.docs.length} products from Firestore',
      );

      List<ProductModel> allProducts =
          snapshot.docs
              .map(
                (doc) => ProductModel.fromMap(
                  doc.id,
                  doc.data() as Map<String, dynamic>,
                ),
              )
              .toList();

      if (searchQuery.trim().isEmpty) {
        log(
          ' SearchService: Empty query, returning ${allProducts.length} products',
        );
        return allProducts;
      }

      final normalizedQuery = searchQuery.toLowerCase().trim();

      final List<ProductModel> matchingProducts =
          allProducts.where((product) {
            final nameMatch = product.name.toLowerCase().contains(
              normalizedQuery,
            );

            final descriptionMatch =
                product.description.toLowerCase().contains(normalizedQuery) ||
                false;

            final brandMatch =
                product.brand?.toLowerCase().contains(normalizedQuery) ?? false;

            return nameMatch || descriptionMatch || brandMatch;
          }).toList();

      log(' SearchService: Found ${matchingProducts.length} matching products');
      return matchingProducts;
    } catch (e, stackTrace) {
      log(' SearchService: Error searching products: $e');
      log(' SearchService: Stack trace: $stackTrace');
      return [];
    }
  }

  Future<List<ProductModel>> searchByPriceRange({
    double? minPrice,
    double? maxPrice,
    String? category,
  }) async {
    log(' SearchService: Searching by price range');
    if (minPrice != null) log(' SearchService: Min price: $minPrice');
    if (maxPrice != null) log(' SearchService: Max price: $maxPrice');

    try {
      Query query = _firestore.collection('products');

      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      final QuerySnapshot snapshot = await query.get();
      log(
        ' SearchService: Fetched ${snapshot.docs.length} products from Firestore',
      );

      List<ProductModel> allProducts =
          snapshot.docs
              .map(
                (doc) => ProductModel.fromMap(
                  doc.id,
                  doc.data() as Map<String, dynamic>,
                ),
              )
              .toList();

      final List<ProductModel> matchingProducts =
          allProducts.where((product) {
            final discountedPrice = product.discountedPrice;

            if (minPrice != null && discountedPrice < minPrice) {
              return false;
            }

            if (maxPrice != null && discountedPrice > maxPrice) {
              return false;
            }

            return true;
          }).toList();

      log(
        ' SearchService: Found ${matchingProducts.length} products in price range',
      );
      return matchingProducts;
    } catch (e, stackTrace) {
      log(' SearchService: Error searching by price: $e');
      log(' SearchService: Stack trace: $stackTrace');
      return [];
    }
  }

  // List of products matching all criteria
  Future<List<ProductModel>> combinedSearch({
    String? searchQuery,
    double? minPrice,
    double? maxPrice,
    String? category,
  }) async {
    try {
      List<ProductModel> textResults;
      if (searchQuery != null && searchQuery.trim().isNotEmpty) {
        textResults = await searchProducts(searchQuery, category: category);
      } else {
        Query query = _firestore.collection('products');
        if (category != null && category.isNotEmpty) {
          query = query.where('category', isEqualTo: category);
        }
        final QuerySnapshot snapshot = await query.get();
        textResults =
            snapshot.docs
                .map(
                  (doc) => ProductModel.fromMap(
                    doc.id,
                    doc.data() as Map<String, dynamic>,
                  ),
                )
                .toList();
      }

      List<ProductModel> finalResults =
          textResults.where((product) {
            final discountedPrice = product.discountedPrice;

            if (minPrice != null && discountedPrice < minPrice) {
              return false;
            }

            if (maxPrice != null && discountedPrice > maxPrice) {
              return false;
            }

            return true;
          }).toList();

      log(
        ' SearchService: Combined search found ${finalResults.length} products',
      );
      return finalResults;
    } catch (e) {
      log(' SearchService: Error in combined search: $e');

      return [];
    }
  }
}
