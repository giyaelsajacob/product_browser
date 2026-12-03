import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../models/product_page.dart';

/// Persists fetched products so they stay available offline.
///
/// The cache stores the catalogue as one ordered list mirroring the API's
/// pagination order, plus the server's `total`. Pages are loaded
/// sequentially from `skip = 0`, so a page at `skip` replaces everything
/// from that index onward, which keeps the cache consistent after a refresh.
class ProductLocalDataSource {
  ProductLocalDataSource(this._prefs);

  static const cacheKey = 'product_cache_v1';

  final SharedPreferences _prefs;

  Future<void> savePage(ProductPage page) async {
    final cached = _read();
    final existing = cached?.products ?? const <Product>[];
    final head = existing.length >= page.skip
        ? existing.take(page.skip).toList()
        : existing.toList();
    final merged = [...head, ...page.products];

    await _prefs.setString(
      cacheKey,
      jsonEncode({
        'total': page.total,
        'savedAt': DateTime.now().toIso8601String(),
        'products': merged.map((p) => p.toJson()).toList(),
      }),
    );
  }

  /// Returns the cached slice for `skip`/`limit`, or null when nothing is
  /// cached for that range.
  ProductPage? readPage({required int skip, required int limit}) {
    final cached = _read();
    if (cached == null || skip >= cached.products.length) return null;
    final slice = cached.products.skip(skip).take(limit).toList();
    // Only report items we actually hold as available, so the list does not
    // try to page past the end of the cache while offline.
    return ProductPage(
      products: slice,
      total: cached.products.length,
      skip: skip,
      limit: limit,
      fromCache: true,
    );
  }

  Future<void> clear() => _prefs.remove(cacheKey);

  _CachedCatalogue? _read() {
    final raw = _prefs.getString(cacheKey);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final products = (json['products'] as List)
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();
      return _CachedCatalogue(products);
    } catch (_) {
      // A corrupt cache must never crash the app; treat it as empty.
      return null;
    }
  }
}

class _CachedCatalogue {
  const _CachedCatalogue(this.products);
  final List<Product> products;
}
