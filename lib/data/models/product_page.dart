import 'product.dart';

/// One page of results from `GET /products?limit=&skip=`.
class ProductPage {
  const ProductPage({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
    this.fromCache = false,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  /// True when this page was served from the offline cache instead of the
  /// network.
  final bool fromCache;

  bool get hasMore => skip + products.length < total;

  factory ProductPage.fromJson(Map<String, dynamic> json) {
    final raw = json['products'];
    return ProductPage(
      products: raw is List
          ? raw.whereType<Map<String, dynamic>>().map(Product.fromJson).toList()
          : const [],
      total: (json['total'] as num?)?.toInt() ?? 0,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? 0,
    );
  }
}
