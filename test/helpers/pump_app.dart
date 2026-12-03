import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:product_browser/app.dart';
import 'package:product_browser/core/app_theme.dart';
import 'package:product_browser/data/repositories/product_repository.dart';
import 'package:provider/provider.dart';
import 'package:product_browser/shared/widgets/app_network_image.dart';

/// Widget tests have no network: images render as a keyed placeholder.
Widget testImageBuilder(BuildContext context, String url, BoxFit fit) =>
    ColoredBox(key: ValueKey('img:$url'), color: Colors.grey);

extension PumpApp on WidgetTester {
  Future<void> pumpProductApp(ProductRepository repository) =>
      pumpWidget(ProductBrowserApp(
        repository: repository,
        imageBuilder: testImageBuilder,
      ));

  /// Pumps a single screen/widget with the theme and image builder.
  Future<void> pumpScreen(Widget child) => pumpWidget(
        Provider<NetworkImageBuilder>.value(
          value: testImageBuilder,
          child: MaterialApp(theme: AppTheme.light(), home: child),
        ),
      );
}
