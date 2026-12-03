import 'package:flutter_test/flutter_test.dart';
import 'package:product_browser/data/models/product.dart';
import 'package:product_browser/data/models/product_page.dart';

import '../helpers/fixtures.dart';

void main() {
  group('Product.fromJson', () {
    test('parses every field DummyJSON returns', () {
      final p = Product.fromJson(productJson());

      expect(p.id, 1);
      expect(p.title, 'Essence Mascara Lash Princess');
      expect(p.category, 'beauty');
      expect(p.price, 9.99);
      expect(p.discountPercentage, 10);
      expect(p.rating, 4.5);
      expect(p.stock, 5);
      expect(p.brand, 'Essence');
      expect(p.sku, 'RCH45Q1A');
      expect(p.weight, 2);
      expect(p.dimensions!.depth, 28.01);
      expect(p.warrantyInformation, '1 month warranty');
      expect(p.shippingInformation, 'Ships in 1 month');
      expect(p.availabilityStatus, 'Low Stock');
      expect(p.returnPolicy, '30 days return policy');
      expect(p.minimumOrderQuantity, 24);
      expect(p.tags, ['beauty', 'mascara']);
      expect(p.images, hasLength(3));
      expect(p.reviews, hasLength(2));
      expect(p.reviews.first.reviewerName, 'John Doe');
      expect(p.reviews.first.date, DateTime.utc(2024, 5, 23, 8, 56, 21, 618));
      expect(p.meta!.barcode, '9164035109868');
    });

    test('tolerates missing optional fields and int/double mixing', () {
      final p = Product.fromJson({
        'id': 7,
        'title': 'Apple',
        'price': 2, // int instead of double
        'rating': '4.1', // string instead of number
      });

      expect(p.price, 2.0);
      expect(p.rating, 4.1);
      expect(p.brand, isNull);
      expect(p.dimensions, isNull);
      expect(p.reviews, isEmpty);
      expect(p.images, isEmpty);
      expect(p.description, '');
    });

    test('blank brand is treated as absent', () {
      expect(Product.fromJson(productJson()..['brand'] = '  ').brand, isNull);
    });

    test('toJson round-trips through fromJson', () {
      final original = Product.fromJson(productJson());
      final copy = Product.fromJson(original.toJson());

      expect(copy.toJson(), original.toJson());
    });

    test('does not keep reviewer emails', () {
      final json = Product.fromJson(productJson()).toJson();
      expect(json.toString(), isNot(contains('@')));
    });
  });

  group('derived values', () {
    test('originalPrice reverses the discount', () {
      final p = Product.fromJson(productJson(price: 90, discountPercentage: 10));
      expect(p.originalPrice, closeTo(100, 0.001));
      expect(p.hasDiscount, isTrue);
    });

    test('originalPrice equals price without discount', () {
      final p = Product.fromJson(productJson(price: 50, discountPercentage: 0));
      expect(p.originalPrice, 50);
      expect(p.hasDiscount, isFalse);
    });

    test('galleryImages falls back to the thumbnail', () {
      final p = Product.fromJson(productJson(images: []));
      expect(p.galleryImages, [p.thumbnail]);
    });
  });

  group('ProductPage', () {
    test('parses pagination and computes hasMore', () {
      final page = ProductPage.fromJson(pageJson(skip: 0, count: 20, total: 30));
      expect(page.products, hasLength(20));
      expect(page.total, 30);
      expect(page.hasMore, isTrue);

      final last = ProductPage.fromJson(pageJson(skip: 20, count: 10, total: 30));
      expect(last.hasMore, isFalse);
    });
  });
}
