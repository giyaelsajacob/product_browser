import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:product_browser/core/app_exception.dart';
import 'package:product_browser/data/datasources/product_local_data_source.dart';
import 'package:product_browser/data/datasources/product_remote_data_source.dart';
import 'package:product_browser/data/repositories/product_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fixtures.dart';

void main() {
  late SharedPreferences prefs;
  late ProductLocalDataSource local;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    local = ProductLocalDataSource(prefs);
  });

  group('ProductLocalDataSource', () {
    test('returns null when nothing is cached', () {
      expect(local.readPage(skip: 0, limit: 20), isNull);
    });

    test('stores pages in order and serves slices', () async {
      await local.savePage(samplePage(skip: 0, count: 3, total: 6));
      await local.savePage(samplePage(skip: 3, count: 3, total: 6));

      final first = local.readPage(skip: 0, limit: 4)!;
      expect(first.products.map((p) => p.id), [1, 2, 3, 4]);
      expect(first.fromCache, isTrue);
      expect(first.hasMore, isTrue);

      final rest = local.readPage(skip: 4, limit: 4)!;
      expect(rest.products.map((p) => p.id), [5, 6]);
      expect(rest.hasMore, isFalse);
    });

    test('saving the first page again replaces stale later pages', () async {
      await local.savePage(samplePage(skip: 0, count: 3, total: 6));
      await local.savePage(samplePage(skip: 3, count: 3, total: 6));
      await local.savePage(samplePage(skip: 0, count: 3, total: 6));

      expect(local.readPage(skip: 3, limit: 3), isNull);
    });

    test('corrupt cache is treated as empty', () async {
      await prefs.setString(ProductLocalDataSource.cacheKey, '{not json');
      expect(local.readPage(skip: 0, limit: 20), isNull);
    });
  });

  group('CachedProductRepository', () {
    var online = true;
    late CachedProductRepository repository;

    setUp(() {
      online = true;
      final client = MockClient((request) async {
        if (!online) throw http.ClientException('offline');
        final skip = int.parse(request.url.queryParameters['skip']!);
        return http.Response(pageBody(skip: skip, count: 2, total: 4), 200);
      });
      repository = CachedProductRepository(
        remote: ProductRemoteDataSource(client: client),
        local: local,
      );
    });

    test('returns fresh data and caches it while online', () async {
      final page = await repository.fetchProducts(skip: 0, limit: 2);

      expect(page.fromCache, isFalse);
      expect(local.readPage(skip: 0, limit: 2)!.products, hasLength(2));
    });

    test('falls back to cached data when offline', () async {
      await repository.fetchProducts(skip: 0, limit: 2);
      online = false;

      final page = await repository.fetchProducts(skip: 0, limit: 2);

      expect(page.fromCache, isTrue);
      expect(page.products.map((p) => p.title), ['Product 1', 'Product 2']);
    });

    test('rethrows NetworkException when offline with no cache', () async {
      online = false;

      await expectLater(
        repository.fetchProducts(skip: 0, limit: 2),
        throwsA(isA<NetworkException>()),
      );
    });

    test('rethrows when offline and the requested page was never cached',
        () async {
      await repository.fetchProducts(skip: 0, limit: 2);
      online = false;

      await expectLater(
        repository.fetchProducts(skip: 2, limit: 2),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}
