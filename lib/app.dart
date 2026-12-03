import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'data/repositories/product_repository.dart';
import 'features/products/screens/product_list_screen.dart';
import 'features/products/state/product_list_controller.dart';
import 'shared/widgets/app_network_image.dart';

/// Root widget. Dependencies are passed in so tests can supply fakes.
class ProductBrowserApp extends StatelessWidget {
  const ProductBrowserApp({
    super.key,
    required this.repository,
    this.imageBuilder = cachedNetworkImageBuilder,
  });

  final ProductRepository repository;
  final NetworkImageBuilder imageBuilder;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ProductRepository>.value(value: repository),
        Provider<NetworkImageBuilder>.value(value: imageBuilder),
        ChangeNotifierProvider(
          create: (_) => ProductListController(repository),
        ),
      ],
      child: MaterialApp(
        title: 'Product Browser',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const ProductListScreen(),
      ),
    );
  }
}
