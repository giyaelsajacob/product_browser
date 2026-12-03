import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/app_theme.dart';
import '../../../data/models/product.dart';
import '../../../shared/widgets/product_card.dart';
import '../../../shared/widgets/state_views.dart';
import '../state/product_list_controller.dart';
import 'product_detail_screen.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = context.read<ProductListController>();
      if (controller.status == ProductListStatus.initial) controller.load();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      context.read<ProductListController>().loadMore();
    }
  }

  Future<void> _onRefresh() async {
    final error = await context.read<ProductListController>().refresh();
    if (error != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  void _openDetails(Product product) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailScreen(product: product),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ProductListController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: switch (controller.status) {
        ProductListStatus.initial ||
        ProductListStatus.loading =>
          const LoadingView(),
        ProductListStatus.error => ErrorView(
            message: controller.errorMessage ?? 'Something went wrong.',
            onRetry: controller.load,
          ),
        ProductListStatus.empty => RefreshIndicator(
            onRefresh: _onRefresh,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: constraints.maxHeight,
                  child: EmptyView(onRetry: controller.load),
                ),
              ),
            ),
          ),
        ProductListStatus.success => _buildList(controller),
      },
    );
  }

  Widget _buildList(ProductListController controller) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: CustomScrollView(
        key: const PageStorageKey('product-list'),
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (controller.isOffline)
            const SliverToBoxAdapter(child: OfflineBanner()),
          SliverPadding(
            padding: const EdgeInsets.all(Spacing.lg),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 240,
                mainAxisExtent: 300,
                crossAxisSpacing: Spacing.md,
                mainAxisSpacing: Spacing.md,
              ),
              itemCount: controller.products.length,
              itemBuilder: (context, index) {
                final product = controller.products[index];
                return ProductCard(
                  product: product,
                  onTap: () => _openDetails(product),
                );
              },
            ),
          ),
          SliverToBoxAdapter(child: _ListFooter(controller: controller)),
        ],
      ),
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.controller});

  final ProductListController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Widget child;
    if (controller.isLoadingMore) {
      child = const CircularProgressIndicator();
    } else if (controller.loadMoreError != null) {
      child = Column(
        children: [
          Text(
            controller.loadMoreError!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          TextButton.icon(
            onPressed: controller.loadMore,
            icon: const Icon(Icons.refresh),
            label: const Text('Try again'),
          ),
        ],
      );
    } else if (!controller.hasMore) {
      child = Text(
        'You\'ve seen all ${controller.products.length} products',
        style: theme.textTheme.bodySmall
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      );
    } else {
      child = const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Spacing.lg,
        0,
        Spacing.lg,
        Spacing.xl,
      ),
      child: Center(child: child),
    );
  }
}

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.sm, Spacing.lg, 0),
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off_rounded, color: scheme.onTertiaryContainer),
          const SizedBox(width: Spacing.md),
          Expanded(
            child: Text(
              'You\'re offline. Showing saved products.',
              style: TextStyle(color: scheme.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
