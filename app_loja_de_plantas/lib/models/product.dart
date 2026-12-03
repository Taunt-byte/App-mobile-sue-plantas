import 'package:flutter/material.dart';

enum ProductCategory {
  plantas('Plantas', Icons.local_florist_outlined),
  vasos('Vasos', Icons.yard_outlined),
  ferramentas('Ferramentas', Icons.handyman_outlined),
  sementes('Sementes', Icons.grass),
  adubos('Adubos e substratos', Icons.eco_outlined);

  const ProductCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

@immutable
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.icon,
    required this.color,
    this.oldPrice,
    this.highlights = const [],
  });

  final String id;
  final String name;
  final ProductCategory category;
  final double price;

  /// Preço "de" (riscado) quando o produto está em promoção.
  final double? oldPrice;
  final String description;

  /// Informações rápidas exibidas como etiquetas (luz, rega, material...).
  final List<String> highlights;

  /// Ilustração do produto (ícone + cor), para o app funcionar sem imagens.
  final IconData icon;
  final Color color;

  bool get onSale => oldPrice != null && oldPrice! > price;

  int get discountPercent =>
      onSale ? (((oldPrice! - price) / oldPrice!) * 100).round() : 0;
}
