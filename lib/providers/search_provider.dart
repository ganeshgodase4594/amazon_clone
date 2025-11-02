import 'dart:developer';

import 'package:amazon_clone/models/product_model.dart';
import 'package:amazon_clone/services/search_service.dart';
import 'package:flutter/foundation.dart';

class SearchProvider extends ChangeNotifier {
  final SearchService _searchService = SearchService();

  String _searchQuery = '';
  List<ProductModel> _searchResults = [];
  bool _isSearching = false;
  String? _errorMessage;

  String get searchQuery => _searchQuery;
  List<ProductModel> get searchResults => _searchResults;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;
  bool get hasResults => _searchResults.isNotEmpty;
  int get resultCount => _searchResults.length;

  void clearSearch() {
    _searchQuery = '';
    _searchResults = [];
    _isSearching = false;
    _errorMessage = null;
    notifyListeners();
    log(' SearchProvider: Search cleared');
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> searchProducts(String query, {String? category}) async {
    if (query.trim().isEmpty) {
      clearSearch();
      return;
    }

    _searchQuery = query;
    _isSearching = true;
    _errorMessage = null;
    _searchResults = [];
    notifyListeners();

    log(' SearchProvider: Starting search for "$query"');

    try {
      final results = await _searchService.searchProducts(
        query,
        category: category,
      );

      _searchResults = results;
      _isSearching = false;
      _errorMessage = null;

      log(' SearchProvider: Search completed. Found ${results.length} results');
      notifyListeners();
    } catch (e, stackTrace) {
      _isSearching = false;
      _errorMessage = 'Error searching products: $e';
      _searchResults = [];

      log(' SearchProvider: Search error: $e');
      log(' SearchProvider: Stack trace: $stackTrace');
      notifyListeners();
    }
  }

  Future<void> searchByPriceRange({
    double? minPrice,
    double? maxPrice,
    String? category,
  }) async {
    _isSearching = true;
    _errorMessage = null;
    _searchResults = [];
    notifyListeners();

    log(' SearchProvider: Starting price range search');

    try {
      final results = await _searchService.searchByPriceRange(
        minPrice: minPrice,
        maxPrice: maxPrice,
        category: category,
      );

      _searchResults = results;
      _isSearching = false;
      _errorMessage = null;

      log(
        ' SearchProvider: Price search completed. Found ${results.length} results',
      );
      notifyListeners();
    } catch (e, stackTrace) {
      _isSearching = false;
      _errorMessage = 'Error searching by price: $e';
      _searchResults = [];

      log(' SearchProvider: Price search error: $e');
      log(' SearchProvider: Stack trace: $stackTrace');
      notifyListeners();
    }
  }

  Future<void> combinedSearch({
    String? searchQuery,
    double? minPrice,
    double? maxPrice,
    String? category,
  }) async {
    _searchQuery = searchQuery ?? '';
    _isSearching = true;
    _errorMessage = null;
    _searchResults = [];
    notifyListeners();

    log(' SearchProvider: Starting combined search');

    try {
      final results = await _searchService.combinedSearch(
        searchQuery: searchQuery,
        minPrice: minPrice,
        maxPrice: maxPrice,
        category: category,
      );

      _searchResults = results;
      _isSearching = false;
      _errorMessage = null;

      log(
        ' SearchProvider: Combined search completed. Found ${results.length} results',
      );
      notifyListeners();
    } catch (e, stackTrace) {
      _isSearching = false;
      _errorMessage = 'Error in combined search: $e';
      _searchResults = [];

      log(' SearchProvider: Combined search error: $e');
      log(' SearchProvider: Stack trace: $stackTrace');
      notifyListeners();
    }
  }
}
