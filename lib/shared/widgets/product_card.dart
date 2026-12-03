import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../data/models/product.dart';
import 'app_network_image.dart';
import 'price_tag.dart';
import 'rating_stars.dart';

/// Grid tile for a product in the listing.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  static String heroTag(Product p) => 'product-image-${p.id}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      child: InkWell(
        key: ValueKey('product-card-${product.id}'),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(
                    color: scheme.surfaceContainer,
                    child: Hero(
                      tag: heroTag(product),
                      child: Padding(
                        padding: const EdgeInsets.all(Spacing.sm),
                        child: AppNetworkImage(product.thumbnail),
                      ),
                    ),
                  ),
                  if (product.hasDiscount)
                    Positioned(
                      top: Spacing.sm,
                      left: Spacing.sm,
                      child: DiscountBadge(
                        discountPercentage: product.discountPercentage,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.md,
                Spacing.sm,
                Spacing.md,
                Spacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    humanize(product.category).toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      letterSpacing: .6,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600, height: 1.25),
                  ),
                  const SizedBox(height: Spacing.xs),
                  RatingStars(rating: product.rating, size: 14),
                  const SizedBox(height: Spacing.xs),
                  PriceTag(
                    price: product.price,
                    originalPrice: product.originalPrice,
                    discountPercentage: product.discountPercentage,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
