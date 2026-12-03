import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../data/models/product.dart';
import '../../../shared/widgets/app_network_image.dart';
import '../../../shared/widgets/price_tag.dart';
import '../../../shared/widgets/product_card.dart';
import '../../../shared/widgets/rating_stars.dart';
import '../../../shared/widgets/section_card.dart';

/// Full product information. The listing response already contains every
/// field DummyJSON exposes, so no extra request is needed and the screen
/// works offline for any product that was listed.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: (width * 0.95).clamp(300.0, 480.0),
              child: ProductGallery(product: product),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(Spacing.lg),
            sliver: SliverList.list(
              children: [
                _Header(product: product),
                const SizedBox(height: Spacing.lg),
                SectionCard(
                  title: 'Description',
                  child: Text(
                    product.description,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ),
                const SizedBox(height: Spacing.md),
                _Specifications(product: product),
                if (product.reviews.isNotEmpty) ...[
                  const SizedBox(height: Spacing.md),
                  _Reviews(reviews: product.reviews),
                ],
                SizedBox(height: MediaQuery.paddingOf(context).bottom),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Swipeable image gallery with page dots and a thumbnail strip.
class ProductGallery extends StatefulWidget {
  const ProductGallery({super.key, required this.product});

  final Product product;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  final _pageController = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.product.galleryImages;
    final scheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: scheme.surfaceContainer,
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              key: const ValueKey('gallery-pageview'),
              controller: _pageController,
              itemCount: images.isEmpty ? 1 : images.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, i) {
                final image = Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: images.isEmpty
                      ? const ImagePlaceholder()
                      : AppNetworkImage(images[i]),
                );
                // Only the first image shares the hero with the list tile.
                return i == 0
                    ? Hero(
                        tag: ProductCard.heroTag(widget.product),
                        child: image,
                      )
                    : image;
              },
            ),
          ),
          if (images.length > 1)
            SizedBox(
              height: 64,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: Spacing.lg,
                  vertical: Spacing.sm,
                ),
                itemCount: images.length,
                separatorBuilder: (_, _) => const SizedBox(width: Spacing.sm),
                itemBuilder: (context, i) {
                  final selected = i == _index;
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: 'Image ${i + 1} of ${images.length}',
                    child: GestureDetector(
                      key: ValueKey('gallery-thumb-$i'),
                      onTap: () => _goTo(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 48,
                        decoration: BoxDecoration(
                          color: scheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            width: 2,
                            color: selected
                                ? scheme.primary
                                : Colors.transparent,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: AppNetworkImage(images[i]),
                      ),
                    ),
                  );
                },
              ),
            ),
          if (images.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.sm),
              child: Text(
                '${_index + 1} / ${images.length}',
                key: const ValueKey('gallery-counter'),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final inStock = product.stock > 0;
    final lowStock = inStock && product.stock < 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            InfoPill(
              icon: Icons.category_outlined,
              label: humanize(product.category),
            ),
            if (product.brand != null)
              InfoPill(
                icon: Icons.sell_outlined,
                label: product.brand!,
                background: scheme.primaryContainer,
                foreground: scheme.onPrimaryContainer,
              ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        Text(
          product.title,
          style: theme.textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: Spacing.sm),
        RatingStars(
          rating: product.rating,
          size: 18,
          reviewCount: product.reviews.length,
        ),
        const SizedBox(height: Spacing.md),
        PriceTag(
          price: product.price,
          originalPrice: product.originalPrice,
          discountPercentage: product.discountPercentage,
          large: true,
        ),
        const SizedBox(height: Spacing.md),
        Wrap(
          spacing: Spacing.sm,
          runSpacing: Spacing.sm,
          children: [
            InfoPill(
              icon: inStock
                  ? Icons.inventory_2_outlined
                  : Icons.remove_shopping_cart_outlined,
              label: product.availabilityStatus ??
                  (inStock ? 'In Stock' : 'Out of Stock'),
              background: !inStock
                  ? scheme.errorContainer
                  : lowStock
                      ? scheme.tertiaryContainer
                      : null,
              foreground: !inStock
                  ? scheme.onErrorContainer
                  : lowStock
                      ? scheme.onTertiaryContainer
                      : null,
            ),
            InfoPill(
              icon: Icons.warehouse_outlined,
              label: '${product.stock} in stock',
            ),
          ],
        ),
        if (product.tags.isNotEmpty) ...[
          const SizedBox(height: Spacing.md),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.sm,
            children: [
              for (final tag in product.tags)
                Text(
                  '#$tag',
                  style: theme.textTheme.bodySmall
                      ?.copyWith(color: scheme.primary),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Specifications extends StatelessWidget {
  const _Specifications({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final dims = product.dimensions;
    final rows = <InfoRow>[
      if (product.brand != null)
        InfoRow(icon: Icons.sell_outlined, label: 'Brand', value: product.brand!),
      InfoRow(
        icon: Icons.category_outlined,
        label: 'Category',
        value: humanize(product.category),
      ),
      InfoRow(
        icon: Icons.discount_outlined,
        label: 'Discount',
        value: formatPercent(product.discountPercentage),
      ),
      InfoRow(
        icon: Icons.inventory_2_outlined,
        label: 'Stock',
        value: '${product.stock} units',
      ),
      if (product.sku != null)
        InfoRow(icon: Icons.qr_code_2, label: 'SKU', value: product.sku!),
      if (product.weight != null)
        InfoRow(
          icon: Icons.scale_outlined,
          label: 'Weight',
          value: formatNumber(product.weight!),
        ),
      if (dims != null)
        InfoRow(
          icon: Icons.straighten,
          label: 'Dimensions',
          value: '${formatNumber(dims.width)} × ${formatNumber(dims.height)}'
              ' × ${formatNumber(dims.depth)}',
        ),
      if (product.minimumOrderQuantity != null)
        InfoRow(
          icon: Icons.shopping_basket_outlined,
          label: 'Min. order',
          value: '${product.minimumOrderQuantity}',
        ),
      if (product.warrantyInformation != null)
        InfoRow(
          icon: Icons.verified_user_outlined,
          label: 'Warranty',
          value: product.warrantyInformation!,
        ),
      if (product.shippingInformation != null)
        InfoRow(
          icon: Icons.local_shipping_outlined,
          label: 'Shipping',
          value: product.shippingInformation!,
        ),
      if (product.returnPolicy != null)
        InfoRow(
          icon: Icons.assignment_return_outlined,
          label: 'Returns',
          value: product.returnPolicy!,
        ),
      if (product.meta?.barcode != null)
        InfoRow(
          icon: Icons.barcode_reader,
          label: 'Barcode',
          value: product.meta!.barcode!,
        ),
    ];

    return SectionCard(
      title: 'Product details',
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _Reviews extends StatelessWidget {
  const _Reviews({required this.reviews});

  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SectionCard(
      title: 'Reviews (${reviews.length})',
      child: Column(
        children: [
          for (var i = 0; i < reviews.length; i++) ...[
            if (i > 0) const Divider(height: Spacing.xl),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 18,
                  child: Text(
                    reviews[i].reviewerName.isNotEmpty
                        ? reviews[i].reviewerName[0].toUpperCase()
                        : '?',
                  ),
                ),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              reviews[i].reviewerName,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          if (reviews[i].date != null)
                            Text(
                              formatDate(reviews[i].date!),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      RatingStars(
                        rating: reviews[i].rating,
                        size: 14,
                        showValue: false,
                      ),
                      const SizedBox(height: Spacing.xs),
                      Text(reviews[i].comment),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
