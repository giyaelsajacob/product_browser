import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/app_exception.dart';
import '../models/product_page.dart';

/// Talks to the DummyJSON Products API over HTTP.
class ProductRemoteDataSource {
  ProductRemoteDataSource({
    required http.Client client,
    this.baseUrl = 'https://dummyjson.com',
    this.timeout = const Duration(seconds: 15),
  }) : _client = client;

  final http.Client _client;
  final String baseUrl;
  final Duration timeout;

  Future<ProductPage> fetchProducts({required int skip, required int limit}) {
    final uri = Uri.parse('$baseUrl/products').replace(
      queryParameters: {'limit': '$limit', 'skip': '$skip'},
    );
    return _get(uri, (json) => ProductPage.fromJson(json));
  }

  Future<T> _get<T>(Uri uri, T Function(Map<String, dynamic>) parse) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw const NetworkException('The request timed out. Please try again.');
    } on http.ClientException {
      // Covers socket errors, DNS failures and connection resets on all
      // platforms (http wraps SocketException in a ClientException).
      throw const NetworkException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException(response.statusCode);
    }

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) throw const FormatException();
      return parse(decoded);
    } on FormatException {
      throw const DataFormatException();
    } on TypeError {
      throw const DataFormatException();
    }
  }
}
