import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:product_browser/core/app_exception.dart';
import 'package:product_browser/data/models/product_page.dart';
import 'package:product_browser/features/products/state/product_list_controller.dart';

import '../helpers/fake_repository.dart';
import '../helpers/fixtures.dart';

void main() {
  test('load moves loading -> success with products', () async {
    final pending = Completer<ProductPage>();
    final controller = ProductListController(
      FakeProductRepository([pending]),
      pageSize: 3,
    );

    final future = controller.load();
    expect(controller.status, ProductListStatus.loading);

    pending.complete(samplePage(count: 3, total: 10));
    await future;

    expect(controller.status, ProductListStatus.success);
    expect(controller.products, hasLength(3));
    expect(controller.hasMore, isTrue);
    expect(controller.isOffline, isFalse);
  });

  test('empty response yields empty state', () async {
    final controller = ProductListController(
      FakeProductRepository([samplePage(count: 0, total: 0)]),
    );
    await controller.load();
    expect(controller.status, ProductListStatus.empty);
  });

  test('failure yields error state, retry recovers', () async {
    final repo = FakeProductRepository([
      const NetworkException(),
      samplePage(count: 2, total: 2),
    ]);
    final controller = ProductListController(repo);

    await controller.load();
    expect(controller.status, ProductListStatus.error);
    expect(controller.errorMessage, contains('internet'));

    await controller.load();
    expect(controller.status, ProductListStatus.success);
    expect(controller.errorMessage, isNull);
  });

  test('loadMore appends the next page and stops at the end', () async {
    final repo = FakeProductRepository([
      samplePage(skip: 0, count: 2, total: 4),
      samplePage(skip: 2, count: 2, total: 4),
    ]);
    final controller = ProductListController(repo, pageSize: 2);

    await controller.load();
    await controller.loadMore();

    expect(controller.products.map((p) => p.id), [1, 2, 3, 4]);
    expect(controller.hasMore, isFalse);
    expect(repo.calls.last, (skip: 2, limit: 2));

    await controller.loadMore(); // no-op: nothing more to load
    expect(repo.calls, hasLength(2));
  });

  test('loadMore failure keeps items and exposes a retryable error', () async {
    final controller = ProductListController(
      FakeProductRepository([
        samplePage(count: 2, total: 4),
        const ServerException(500),
      ]),
      pageSize: 2,
    );

    await controller.load();
    await controller.loadMore();

    expect(controller.products, hasLength(2));
    expect(controller.loadMoreError, isNotNull);
    expect(controller.status, ProductListStatus.success);
  });

  test('refresh failure keeps the current list and reports the error',
      () async {
    final controller = ProductListController(
      FakeProductRepository([
        samplePage(count: 2, total: 2),
        const NetworkException(),
      ]),
    );

    await controller.load();
    final error = await controller.refresh();

    expect(error, isNotNull);
    expect(controller.status, ProductListStatus.success);
    expect(controller.products, hasLength(2));
  });

  test('cached page marks the controller offline', () async {
    final controller = ProductListController(
      FakeProductRepository([samplePage(count: 2, total: 2, fromCache: true)]),
    );
    await controller.load();
    expect(controller.isOffline, isTrue);
  });
}
