import 'package:flutter/foundation.dart';

import '../../../core/app_exception.dart';
import '../../../data/models/product.dart';
import '../../../data/repositories/product_repository.dart';

enum ProductListStatus { initial, loading, success, empty, error }

/// State holder for the product listing: first load, pull-to-refresh,
/// infinite scroll and offline indication.
class ProductListController extends ChangeNotifier {
  ProductListController(this._repository, {this.pageSize = 20});

  final ProductRepository _repository;
  final int pageSize;

  ProductListStatus _status = ProductListStatus.initial;
  List<Product> _products = const [];
  String? _errorMessage;
  String? _loadMoreError;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  bool _isOffline = false;
  bool _disposed = false;

  ProductListStatus get status => _status;
  List<Product> get products => _products;
  String? get errorMessage => _errorMessage;
  String? get loadMoreError => _loadMoreError;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  /// True when the visible data came from the offline cache.
  bool get isOffline => _isOffline;

  /// First load (and retry from the full-screen error state).
  Future<void> load() async {
    _status = ProductListStatus.loading;
    _errorMessage = null;
    _notify();
    await _fetchFirstPage(keepDataOnError: false);
  }

  /// Pull-to-refresh: keeps the current list visible if the refresh fails
  /// and returns the error message (null on success) for a transient hint.
  Future<String?> refresh() => _fetchFirstPage(keepDataOnError: true);

  Future<void> loadMore() async {
    if (_isLoadingMore || !_hasMore || _status != ProductListStatus.success) {
      return;
    }
    _isLoadingMore = true;
    _loadMoreError = null;
    _notify();
    try {
      final page = await _repository.fetchProducts(
        skip: _products.length,
        limit: pageSize,
      );
      _products = [..._products, ...page.products];
      _hasMore = page.hasMore && page.products.isNotEmpty;
      _isOffline = page.fromCache;
    } on AppException catch (e) {
      _loadMoreError = e.message;
    } catch (_) {
      _loadMoreError = 'Something went wrong.';
    } finally {
      _isLoadingMore = false;
      _notify();
    }
  }

  Future<String?> _fetchFirstPage({required bool keepDataOnError}) async {
    String? failure;
    try {
      final page = await _repository.fetchProducts(skip: 0, limit: pageSize);
      _products = page.products;
      _hasMore = page.hasMore;
      _isOffline = page.fromCache;
      _loadMoreError = null;
      _errorMessage = null;
      _status = page.products.isEmpty
          ? ProductListStatus.empty
          : ProductListStatus.success;
    } catch (e) {
      failure = e is AppException ? e.message : 'Something went wrong.';
      if (!keepDataOnError || _products.isEmpty) {
        _errorMessage = failure;
        _status = ProductListStatus.error;
      }
    }
    _notify();
    return failure;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
