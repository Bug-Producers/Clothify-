import 'package:flutter/material.dart';

/// Displays a product image with a graceful offline/error placeholder.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String imageUrl;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final placeholder = ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.checkroom_rounded,
          size: 36,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );

    final Widget imageWidget = imageUrl.isEmpty
        ? placeholder
        : Image.network(
            imageUrl,
            fit: fit,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return placeholder;
            },
            errorBuilder: (_, _, _) => placeholder,
          );

    if (borderRadius == null) return imageWidget;
    return ClipRRect(
      borderRadius: borderRadius!,
      child: imageWidget,
    );
  }
}
