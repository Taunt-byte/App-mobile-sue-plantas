import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/core/formatters.dart';
import 'package:app_loja_de_plantas/core/responsive.dart';
import 'package:app_loja_de_plantas/models/product.dart';
import 'package:app_loja_de_plantas/screens/cart_screen.dart';
import 'package:app_loja_de_plantas/state/cart_controller.dart';
import 'package:app_loja_de_plantas/state/review_controller.dart';
import 'package:app_loja_de_plantas/state/scope.dart';
import 'package:app_loja_de_plantas/widgets/common.dart';
import 'package:app_loja_de_plantas/widgets/product_image.dart';
import 'package:app_loja_de_plantas/widgets/rating.dart';
import 'package:app_loja_de_plantas/widgets/reviews_section.dart';

/// Detalhes do produto. Em telas largas, imagem e informações ficam lado a lado.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({super.key, required this.product});

  final Product product;

  static Future<void> open(BuildContext context, Product product) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ProductDetailsScreen(product: product)),
    );
  }

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;

  void _addToCart() {
    context.read<CartController>().add(widget.product, quantity: _quantity);
    showAppSnackBar(
      context,
      '${plural(_quantity, 'item adicionado', 'itens adicionados')} ao carrinho',
      action: SnackBarAction(label: 'Ver carrinho', onPressed: _openCart),
    );
    setState(() => _quantity = 1);
  }

  void _openCart() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CartScreen(
          onExplore: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(product.category.label),
        actions: [
          const ThemeToggleButton(),
          IconButton(
            tooltip: 'Abrir carrinho',
            onPressed: _openCart,
            icon: const CartBadgeIcon(),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final pad = sidePadding(constraints.maxWidth, maxContent: 1100);
          final wide = constraints.maxWidth >= Breakpoints.expanded;

          final image = Stack(
            children: [
              Positioned.fill(
                child: ProductImage(product: product, borderRadius: 28, hero: true),
              ),
              if (product.onSale)
                Positioned(
                  top: 16,
                  left: 16,
                  child: SaleBadge(percent: product.discountPercent),
                ),
            ],
          );

          final details = [
            _ProductInfo(product: product),
            const SizedBox(height: 32),
            ReviewsSection(product: product),
          ];

          if (wide) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: pad),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: constraints.maxHeight - 32),
                          child: AspectRatio(aspectRatio: 1, child: image),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 32),
                  Expanded(
                    flex: 6,
                    child: ListView(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      children: details,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
            children: [
              AspectRatio(
                aspectRatio: constraints.maxWidth < Breakpoints.medium ? 1.15 : 1.8,
                child: image,
              ),
              const SizedBox(height: 20),
              ...details,
            ],
          );
        },
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    QuantitySelector(
                      value: _quantity,
                      onChanged: (value) => setState(() => _quantity = value),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                        ),
                        onPressed: _addToCart,
                        icon: const Icon(Icons.add_shopping_cart),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Adicionar • ${formatPrice(product.price * _quantity)}',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  const _ProductInfo({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reviews = context.watch<ReviewController>();
    final average = reviews.averageFor(product.id);
    final count = reviews.countFor(product.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            RatingStars(rating: average, size: 18),
            const SizedBox(width: 8),
            Text(
              count == 0
                  ? 'Sem avaliações'
                  : '${formatRating(average)} · ${plural(count, 'avaliação', 'avaliações')}',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: 16),
        PriceTag(product: product, large: true),
        const SizedBox(height: 16),
        Text(
          product.description,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
        if (product.highlights.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final highlight in product.highlights)
                Chip(
                  avatar: Icon(Icons.check_circle_outline,
                      size: 18, color: scheme.onSecondaryContainer),
                  label: Text(highlight),
                  backgroundColor: scheme.secondaryContainer,
                  labelStyle: TextStyle(color: scheme.onSecondaryContainer),
                  side: BorderSide.none,
                  shape: const StadiumBorder(),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
