import '../../core/app_exception.dart';
import '../datasources/product_local_data_source.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/product_page.dart';

/// Abstraction the UI depends on, so state can be tested with fakes.
abstract interface class ProductRepository {
  Future<ProductPage> fetchProducts({required int skip, required int limit});
}

/// Network-first repository with an offline fallback.
///
/// Successful responses are written to the local cache. When the network
/// or server fails, the cached slice for the same range is returned (marked
/// `fromCache`); if nothing is cached the original error is rethrown.
class CachedProductRepository implements ProductRepository {
  CachedProductRepository({
    required ProductRemoteDataSource remote,
    required ProductLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final ProductRemoteDataSource _remote;
  final ProductLocalDataSource _local;

  @override
  Future<ProductPage> fetchProducts({
    required int skip,
    required int limit,
  }) async {
    try {
      final page = await _remote.fetchProducts(skip: skip, limit: limit);
      await _local.savePage(page);
      return page;
    } on AppException catch (error) {
      // Malformed data is a bug, not a connectivity problem: surface it.
      if (error is DataFormatException) rethrow;
      final cached = _local.readPage(skip: skip, limit: limit);
      if (cached != null && cached.products.isNotEmpty) return cached;
      rethrow;
    }
  }
}
