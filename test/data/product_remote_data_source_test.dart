import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:product_browser/core/app_exception.dart';
import 'package:product_browser/data/datasources/product_remote_data_source.dart';

import '../helpers/fixtures.dart';

void main() {
  ProductRemoteDataSource sourceWith(MockClientHandler handler) =>
      ProductRemoteDataSource(
        client: MockClient(handler),
        timeout: const Duration(milliseconds: 200),
      );

  test('requests /products with limit and skip and parses the page', () async {
    late Uri requested;
    final source = sourceWith((request) async {
      requested = request.url;
      return http.Response(pageBody(skip: 20, count: 2, total: 194), 200);
    });

    final page = await source.fetchProducts(skip: 20, limit: 2);

    expect(requested.host, 'dummyjson.com');
    expect(requested.path, '/products');
    expect(requested.queryParameters, {'limit': '2', 'skip': '20'});
    expect(page.products.map((p) => p.id), [21, 22]);
    expect(page.total, 194);
    expect(page.fromCache, isFalse);
  });

  test('non-2xx status throws ServerException', () async {
    final source = sourceWith((_) async => http.Response('oops', 503));

    await expectLater(
      source.fetchProducts(skip: 0, limit: 10),
      throwsA(isA<ServerException>()
          .having((e) => e.statusCode, 'statusCode', 503)),
    );
  });

  test('connection failure throws NetworkException', () async {
    final source = sourceWith(
      (_) async => throw http.ClientException('Failed host lookup'),
    );

    await expectLater(
      source.fetchProducts(skip: 0, limit: 10),
      throwsA(isA<NetworkException>()),
    );
  });

  test('timeout throws NetworkException', () async {
    final source = sourceWith((_) => Completer<http.Response>().future);

    await expectLater(
      source.fetchProducts(skip: 0, limit: 10),
      throwsA(isA<NetworkException>()),
    );
  });

  test('malformed body throws DataFormatException', () async {
    final source = sourceWith((_) async => http.Response('<html>', 200));

    await expectLater(
      source.fetchProducts(skip: 0, limit: 10),
      throwsA(isA<DataFormatException>()),
    );
  });
}
