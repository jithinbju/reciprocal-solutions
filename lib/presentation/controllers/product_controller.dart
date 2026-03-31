import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';

class ProductController extends ChangeNotifier {

  final ProductRepository _repository;
  final Connectivity _connectivity;

  final List<ProductModel> _products = <ProductModel>[];
  bool _isLoading = false;
  String _searchQuery = '';
  String _errorMessage = '';
  bool _isOfflineMode = false;

  String _selectedCategory = '';
  double? _minPrice;
  double? _maxPrice;
  bool _hasMore = true;

  final int _pageSize = 10;
  int _currentPage = 1;
  List<ProductModel> _allProducts = <ProductModel>[];
  List<ProductModel> _filteredProducts = <ProductModel>[];
  Timer? _searchDebounce;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  List<ProductModel> get products => List<ProductModel>.unmodifiable(_products);
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get errorMessage => _errorMessage;
  bool get isOfflineMode => _isOfflineMode;
  String get selectedCategory => _selectedCategory;
  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;
  bool get hasMore => _hasMore;

  ProductController({
    required ProductRepository repository,
    Connectivity? connectivity,
  })  : _repository = repository,
        _connectivity = connectivity ?? Connectivity() {
    _connectivitySubscription =
        _connectivity.onConnectivityChanged.listen((results) async {
      _isOfflineMode = !_hasInternetConnection(results);
      notifyListeners();
      if (!_isOfflineMode && _allProducts.isEmpty) {
        await fetchProducts();
      }
    });
    fetchProducts();
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      final results = await _connectivity.checkConnectivity();
      final isOnline = _hasInternetConnection(results);
      _isOfflineMode = !isOnline;

      final result = isOnline
          ? await _repository.getProducts()
          : await _repository.getCachedProducts();
      _allProducts = result;
      _applyFilters(resetPage: true);

      if (!isOnline && result.isEmpty) {
        _errorMessage = 'Offline mode: no cached products available.';
      }
    } catch (_) {
      _errorMessage = 'Unable to load products. Please try again.';
      _products.clear();
      _hasMore = false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool _hasInternetConnection(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  void updateSearchQuery(String value) {
    _searchQuery = value.trim();
    _searchDebounce?.cancel();
    _searchDebounce = Timer(
      const Duration(milliseconds: 500),
      () => _applyFilters(resetPage: true),
    );
  }

  void updateCategoryFilter(String category) {
    _selectedCategory = category.trim();
    _applyFilters(resetPage: true);
  }

  void updatePriceRange({
    double? minimum,
    double? maximum,
  }) {
    _minPrice = minimum;
    _maxPrice = maximum;
    _applyFilters(resetPage: true);
  }

  void clearFilters() {
    _selectedCategory = '';
    _minPrice = null;
    _maxPrice = null;
    _searchQuery = '';
    _applyFilters(resetPage: true);
  }

  void loadMoreProducts() {
    if (_isLoading || !_hasMore) return;

    _currentPage++;
    final nextBatch = _filteredProducts.take(_currentPage * _pageSize).toList();
    _products
      ..clear()
      ..addAll(nextBatch);
    _hasMore = _products.length < _filteredProducts.length;
    notifyListeners();
  }

  void _applyFilters({required bool resetPage}) {
    final query = _searchQuery.toLowerCase();
    final category = _selectedCategory.toLowerCase();

    _filteredProducts = _allProducts.where((product) {
      final matchesSearch = query.isEmpty ||
          product.title.toLowerCase().contains(query) ||
          product.description.toLowerCase().contains(query);

      final matchesCategory = category.isEmpty ||
          product.category.toLowerCase() == category;

      final matchesMin = _minPrice == null || product.price >= _minPrice!;
      final matchesMax = _maxPrice == null || product.price <= _maxPrice!;

      return matchesSearch && matchesCategory && matchesMin && matchesMax;
    }).toList();

    if (resetPage) {
      _currentPage = 1;
    }

    final visibleCount = _currentPage * _pageSize;
    _products
      ..clear()
      ..addAll(_filteredProducts.take(visibleCount));
    _hasMore = _products.length < _filteredProducts.length;
    notifyListeners();
  }
}

