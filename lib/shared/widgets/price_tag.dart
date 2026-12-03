import 'package:flutter/material.dart';

import '../../core/formatters.dart';

/// Current price, with the pre-discount price struck through and a discount
/// badge when the product is on sale.
class PriceTag extends StatelessWidget {
  const PriceTag({
    super.key,
    required this.price,
    this.originalPrice,
    this.discountPercentage = 0,
    this.large = false,
  });

  final double price;
  final double? originalPrice;
  final double discountPercentage;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final priceStyle = (large
            ? theme.textTheme.headlineSmall
            : theme.textTheme.titleMedium)
        ?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary);
    final showOriginal = discountPercentage > 0 &&
        originalPrice != null &&
        originalPrice! > price;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(formatPrice(price), style: priceStyle),
        if (showOriginal)
          Text(
            formatPrice(originalPrice!),
            style: theme.textTheme.bodySmall?.copyWith(
              decoration: TextDecoration.lineThrough,
              color: scheme.onSurfaceVariant,
              fontSize: large ? 15 : null,
            ),
          ),
        if (large && discountPercentage > 0)
          DiscountBadge(discountPercentage: discountPercentage),
      ],
    );
  }
}

class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.discountPercentage});

  final double discountPercentage;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          '-${formatPercent(discountPercentage)}',
          style: TextStyle(
            color: scheme.onErrorContainer,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
