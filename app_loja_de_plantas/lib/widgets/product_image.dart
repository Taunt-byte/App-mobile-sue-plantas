import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/models/product.dart';

/// Ilustração do produto: fundo em degradê na cor do produto com o ícone
/// no centro. Se adapta automaticamente aos temas claro e escuro.
///
/// Para usar fotos reais, troque o [Icon] por `Image.asset(...)`.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.product,
    this.borderRadius = 16,
    this.hero = false,
  });

  final Product product;
  final double borderRadius;

  /// Ativa a animação de transição entre a lista e a tela de detalhes.
  /// Use só onde o produto aparece uma única vez por tela.
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;

    final start = Color.lerp(product.color, surface, isDark ? 0.70 : 0.80)!;
    final end = Color.lerp(product.color, surface, isDark ? 0.84 : 0.92)!;
    final iconColor =
        isDark ? Color.lerp(product.color, Colors.white, 0.35)! : product.color;

    final image = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [start, end],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: Icon(
            product.icon,
            size: constraints.biggest.shortestSide * 0.42,
            color: iconColor,
            semanticLabel: product.name,
          ),
        ),
      ),
    );

    if (!hero) return image;
    return Hero(tag: 'product-image-${product.id}', child: image);
  }
}
