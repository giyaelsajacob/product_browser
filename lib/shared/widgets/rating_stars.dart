import 'package:flutter/material.dart';

/// Five-star rating with half-star precision and an optional numeric label.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 16,
    this.showValue = true,
    this.reviewCount,
  });

  final double rating;
  final double size;
  final bool showValue;
  final int? reviewCount;

  @override
  Widget build(BuildContext context) {
    const color = Color(0xFFFFA000);
    final clamped = rating.clamp(0, 5).toDouble();
    final textStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: size * 0.8,
          fontWeight: FontWeight.w600,
        );

    return Semantics(
      label: 'Rated ${clamped.toStringAsFixed(1)} out of 5',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 1; i <= 5; i++)
            Icon(
              clamped >= i
                  ? Icons.star_rounded
                  : clamped >= i - 0.5
                      ? Icons.star_half_rounded
                      : Icons.star_outline_rounded,
              size: size,
              color: color,
            ),
          if (showValue) ...[
            const SizedBox(width: 4),
            Text(clamped.toStringAsFixed(1), style: textStyle),
          ],
          if (reviewCount != null) ...[
            const SizedBox(width: 4),
            Text(
              '($reviewCount)',
              style: textStyle?.copyWith(
                fontWeight: FontWeight.w400,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
