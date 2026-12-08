import 'package:flutter/material.dart';

/// Displays a 1–5 star rating row, optionally interactive for review submission.
class RatingStars extends StatelessWidget {
  const RatingStars({
    super.key,
    required this.rating,
    this.size = 18,
    this.onSelected,
  });

  final double rating;
  final double size;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) {
    final starColor = Theme.of(context).colorScheme.secondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final starNumber = index + 1;
        final IconData iconData;
        if (rating >= starNumber) {
          iconData = Icons.star_rounded;
        } else if (rating >= starNumber - 0.5) {
          iconData = Icons.star_half_rounded;
        } else {
          iconData = Icons.star_outline_rounded;
        }

        final star = Icon(iconData, size: size, color: starColor);
        if (onSelected == null) return star;

        return IconButton(
          onPressed: () => onSelected!(starNumber),
          icon: star,
          tooltip: '$starNumber star${starNumber == 1 ? '' : 's'}',
          visualDensity: VisualDensity.compact,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        );
      }),
    );
  }
}
