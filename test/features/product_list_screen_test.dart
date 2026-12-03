import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_browser/core/app_exception.dart';
import 'package:product_browser/data/models/product_page.dart';
import 'package:product_browser/features/products/screens/product_detail_screen.dart';

import '../helpers/fake_repository.dart';
import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  testWidgets('shows a loading indicator, then the product grid',
      (tester) async {
    final pending = Completer<ProductPage>();
    await tester.pumpProductApp(FakeProductRepository([pending]));
    await tester.pump(); // post-frame callback triggers load()

    expect(find.text('Loading products…'), findsOneWidget);

    pending.complete(samplePage(count: 2, total: 2));
    await tester.pumpAndSettle();

    expect(find.text('Product 1'), findsOneWidget);
    expect(find.text('Product 2'), findsOneWidget);
    // Category, price and rating are shown on each card.
    expect(find.text('BEAUTY'), findsNWidgets(2));
    expect(find.text('\$9.99'), findsNWidgets(2));
    expect(find.text('4.5'), findsNWidgets(2));
    // Thumbnail image is requested.
    expect(
      find.byKey(const ValueKey(
        'img:https://cdn.dummyjson.com/products/images/1/thumbnail.png',
      )),
      findsNWidgets(2),
    );
  });

  testWidgets('shows an error with Retry that reloads', (tester) async {
    final repo = FakeProductRepository([
      const NetworkException(),
      samplePage(count: 1, total: 1),
    ]);
    await tester.pumpProductApp(repo);
    await tester.pumpAndSettle();

    expect(find.text('Couldn\'t load products'), findsOneWidget);
    expect(find.textContaining('No internet connection'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Product 1'), findsOneWidget);
    expect(repo.calls, hasLength(2));
  });

  testWidgets('shows the empty state', (tester) async {
    await tester.pumpProductApp(
      FakeProductRepository([samplePage(count: 0, total: 0)]),
    );
    await tester.pumpAndSettle();

    expect(find.text('No products found'), findsOneWidget);
  });

  testWidgets('shows an offline banner for cached data', (tester) async {
    await tester.pumpProductApp(
      FakeProductRepository([samplePage(count: 1, total: 1, fromCache: true)]),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('You\'re offline'), findsOneWidget);
  });

  testWidgets('tapping a product opens its details and back returns',
      (tester) async {
    await tester.pumpProductApp(
      FakeProductRepository([samplePage(count: 2, total: 2)]),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('product-card-2')));
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetailScreen), findsOneWidget);
    // Title appears in the app bar and the header of the selected product.
    expect(
      find.descendant(
        of: find.byType(ProductDetailScreen),
        matching: find.text('Product 2'),
      ),
      findsWidgets,
    );

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetailScreen), findsNothing);
    expect(find.text('Product 2'), findsOneWidget);
  });

  testWidgets('scrolling to the end loads the next page', (tester) async {
    final repo = FakeProductRepository([
      samplePage(skip: 0, count: 20, total: 25),
      samplePage(skip: 20, count: 5, total: 25),
    ]);
    await tester.pumpProductApp(repo);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('You\'ve seen all 25 products'),
      500,
      scrollable: find.byType(Scrollable).first,
    );

    expect(repo.calls.map((c) => c.skip), [0, 20]);
  });
}
