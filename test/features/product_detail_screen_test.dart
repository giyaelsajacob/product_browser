import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_browser/data/models/product.dart';
import 'package:product_browser/features/products/screens/product_detail_screen.dart';

import '../helpers/fixtures.dart';
import '../helpers/pump_app.dart';

void main() {
  Future<void> pumpDetails(WidgetTester tester, Product product) async {
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpScreen(ProductDetailScreen(product: product));
    await tester.pumpAndSettle();
  }

  testWidgets('shows all key product information', (tester) async {
    await pumpDetails(tester, sampleProduct());

    expect(find.text('Essence Mascara Lash Princess'), findsWidgets);
    expect(
      find.text('A popular mascara known for its volumizing effects.'),
      findsOneWidget,
    );
    expect(find.text('\$9.99'), findsOneWidget); // price
    expect(find.text('\$11.10'), findsOneWidget); // pre-discount price
    expect(find.text('-10%'), findsOneWidget); // discount badge
    expect(find.text('4.5'), findsOneWidget); // rating
    expect(find.text('Essence'), findsWidgets); // brand
    expect(find.text('Beauty'), findsWidgets); // category
    expect(find.text('5 in stock'), findsOneWidget);
    expect(find.text('Low Stock'), findsOneWidget);
    expect(find.text('RCH45Q1A'), findsOneWidget);
    expect(find.text('1 month warranty'), findsOneWidget);
    expect(find.text('Ships in 1 month'), findsOneWidget);
    expect(find.text('30 days return policy'), findsOneWidget);
    expect(find.text('Reviews (2)'), findsOneWidget);
    expect(find.text('Highly impressed!'), findsOneWidget);
    expect(find.text('#mascara'), findsOneWidget);
  });

  testWidgets('gallery thumbnails switch the visible image', (tester) async {
    await pumpDetails(tester, sampleProduct());

    expect(find.text('1 / 3'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('gallery-thumb-2')));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('gallery-pageview')),
      const Offset(600, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('2 / 3'), findsOneWidget);
  });

  testWidgets('single-image products hide the thumbnail strip',
      (tester) async {
    await pumpDetails(tester, sampleProduct(images: ['https://x/1.png']));

    expect(find.byKey(const ValueKey('gallery-thumb-0')), findsNothing);
    expect(find.byKey(const ValueKey('gallery-counter')), findsNothing);
  });
}
