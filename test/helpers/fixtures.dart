import 'dart:convert';

import 'package:product_browser/data/models/product.dart';
import 'package:product_browser/data/models/product_page.dart';

/// A product JSON object shaped like DummyJSON's response.
Map<String, dynamic> productJson({
  int id = 1,
  String title = 'Essence Mascara Lash Princess',
  String category = 'beauty',
  double price = 9.99,
  double discountPercentage = 10,
  double rating = 4.5,
  int stock = 5,
  String? brand = 'Essence',
  List<String>? images,
}) =>
    {
      'id': id,
      'title': title,
      'description': 'A popular mascara known for its volumizing effects.',
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'tags': ['beauty', 'mascara'],
      'brand': ?brand,
      'sku': 'RCH45Q1A',
      'weight': 2,
      'dimensions': {'width': 23.17, 'height': 14.43, 'depth': 28.01},
      'warrantyInformation': '1 month warranty',
      'shippingInformation': 'Ships in 1 month',
      'availabilityStatus': 'Low Stock',
      'reviews': [
        {
          'rating': 2,
          'comment': 'Very unhappy with my purchase!',
          'date': '2024-05-23T08:56:21.618Z',
          'reviewerName': 'John Doe',
          'reviewerEmail': 'john.doe@x.dummyjson.com',
        },
        {
          'rating': 5,
          'comment': 'Highly impressed!',
          'date': '2024-05-23T08:56:21.618Z',
          'reviewerName': 'Lucas Gordon',
          'reviewerEmail': 'lucas.gordon@x.dummyjson.com',
        },
      ],
      'returnPolicy': '30 days return policy',
      'minimumOrderQuantity': 24,
      'meta': {
        'createdAt': '2024-05-23T08:56:21.618Z',
        'updatedAt': '2024-05-23T08:56:21.618Z',
        'barcode': '9164035109868',
        'qrCode': 'https://assets.dummyjson.com/public/qr-code.png',
      },
      'images': images ??
          [
            'https://cdn.dummyjson.com/products/images/1/1.png',
            'https://cdn.dummyjson.com/products/images/1/2.png',
            'https://cdn.dummyjson.com/products/images/1/3.png',
          ],
      'thumbnail': 'https://cdn.dummyjson.com/products/images/1/thumbnail.png',
    };

Map<String, dynamic> pageJson({
  required int skip,
  required int count,
  required int total,
}) =>
    {
      'products': [
        for (var i = 0; i < count; i++)
          productJson(id: skip + i + 1, title: 'Product ${skip + i + 1}'),
      ],
      'total': total,
      'skip': skip,
      'limit': count,
    };

String pageBody({required int skip, required int count, required int total}) =>
    jsonEncode(pageJson(skip: skip, count: count, total: total));

Product sampleProduct({int id = 1, String? title, List<String>? images}) =>
    Product.fromJson(productJson(
      id: id,
      title: title ?? 'Essence Mascara Lash Princess',
      images: images,
    ));

ProductPage samplePage({
  int skip = 0,
  int count = 3,
  int total = 3,
  bool fromCache = false,
}) {
  final page = ProductPage.fromJson(
    pageJson(skip: skip, count: count, total: total),
  );
  return ProductPage(
    products: page.products,
    total: page.total,
    skip: page.skip,
    limit: page.limit,
    fromCache: fromCache,
  );
}
