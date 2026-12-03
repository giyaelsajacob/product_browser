import 'dart:async';

import 'package:product_browser/data/models/product_page.dart';
import 'package:product_browser/data/repositories/product_repository.dart';

/// Scriptable repository: each call consumes the next queued response.
/// A response is a [ProductPage], an [Exception] to throw, or a
/// [Completer] that the test completes later (to observe loading states).
class FakeProductRepository implements ProductRepository {
  FakeProductRepository([List<Object>? responses])
      : _responses = [...?responses];

  final List<Object> _responses;
  final List<({int skip, int limit})> calls = [];

  void enqueue(Object response) => _responses.add(response);

  @override
  Future<ProductPage> fetchProducts({
    required int skip,
    required int limit,
  }) async {
    calls.add((skip: skip, limit: limit));
    if (_responses.isEmpty) {
      throw StateError('No response queued for skip=$skip');
    }
    final next = _responses.removeAt(0);
    return switch (next) {
      ProductPage page => page,
      Completer<ProductPage> c => c.future,
      Exception e => throw e,
      _ => throw ArgumentError('Unsupported response $next'),
    };
  }
}
