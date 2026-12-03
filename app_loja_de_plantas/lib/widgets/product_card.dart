import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/models/product.dart';
import 'package:app_loja_de_plantas/screens/product_details_screen.dart';
import 'package:app_loja_de_plantas/state/cart_controller.dart';
import 'package:app_loja_de_plantas/state/review_controller.dart';
import 'package:app_loja_de_plantas/state/scope.dart';
import 'package:app_loja_de_plantas/widgets/common.dart';
import 'package:app_loja_de_plantas/widgets/product_image.dart';
import 'package:app_loja_de_plantas/widgets/rating.dart';

/// Card de produto usado na grade da loja.
class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reviews = context.watch<ReviewController>();

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withAlpha(110)),
      ),
      child: InkWell(
        onTap: () => ProductDetailsScreen.open(context, product),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: ProductImage(product: product, borderRadius: 14, hero: true),
                    ),
                  ),
                  if (product.onSale)
                    Positioned(
                      top: 16,
                      left: 16,
                      child: SaleBadge(percent: product.discountPercent),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 8, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  RatingInline(
                    average: reviews.averageFor(product.id),
                    count: reviews.countFor(product.id),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(child: PriceTag(product: product)),
                      IconButton.filledTonal(
                        tooltip: 'Adicionar ao carrinho',
                        visualDensity: VisualDensity.compact,
                        iconSize: 20,
                        onPressed: () {
                          context.read<CartController>().add(product);
                          showAppSnackBar(context, '${product.name} adicionado ao carrinho');
                        },
                        icon: const Icon(Icons.add_shopping_cart),
                      ),
                    ],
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
