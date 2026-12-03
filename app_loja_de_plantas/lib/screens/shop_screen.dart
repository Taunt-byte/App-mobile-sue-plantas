import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/core/formatters.dart';
import 'package:app_loja_de_plantas/core/responsive.dart';
import 'package:app_loja_de_plantas/data/catalog.dart';
import 'package:app_loja_de_plantas/models/product.dart';
import 'package:app_loja_de_plantas/state/cart_controller.dart';
import 'package:app_loja_de_plantas/widgets/common.dart';
import 'package:app_loja_de_plantas/widgets/product_card.dart';

/// Vitrine: busca, filtro por categoria e grade responsiva de produtos.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _search = TextEditingController();
  String _query = '';
  ProductCategory? _category;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Product> get _filtered {
    final query = _normalize(_query);
    return catalog.where((p) {
      final matchesCategory = _category == null || p.category == _category;
      final matchesQuery = query.isEmpty ||
          _normalize(p.name).contains(query) ||
          _normalize(p.category.label).contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final products = _filtered;
    final showBanner = _query.isEmpty && _category == null;

    // A altura do card acompanha o tamanho de fonte escolhido pelo usuário.
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final cardHeight = 170 + 120 * textScale;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final pad = sidePadding(constraints.maxWidth);
            return CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  snap: true,
                  titleSpacing: pad,
                  title: Row(
                    children: [
                      Icon(Icons.local_florist, color: scheme.primary),
                      const SizedBox(width: 8),
                      const Text('Sue Plantas'),
                    ],
                  ),
                  actions: [
                    const ThemeToggleButton(),
                    SizedBox(width: pad - 8),
                  ],
                ),
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: pad),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      const SizedBox(height: 4),
                      Text(
                        'Encontre o verde que\nfalta na sua casa',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: TextField(
                          controller: _search,
                          onChanged: (value) => setState(() => _query = value),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            hintText: 'Buscar plantas, vasos, ferramentas...',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Limpar busca',
                                    icon: const Icon(Icons.close),
                                    onPressed: () {
                                      _search.clear();
                                      setState(() => _query = '');
                                    },
                                  ),
                            filled: true,
                            fillColor: scheme.surfaceContainerHigh,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(999),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ]),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 40,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.symmetric(horizontal: pad),
                      children: [
                        _CategoryChip(
                          label: 'Todos',
                          icon: Icons.apps,
                          selected: _category == null,
                          onTap: () => setState(() => _category = null),
                        ),
                        for (final category in ProductCategory.values)
                          _CategoryChip(
                            label: category.label,
                            icon: category.icon,
                            selected: _category == category,
                            onTap: () => setState(
                              () => _category = _category == category ? null : category,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (showBanner)
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(pad, 20, pad, 0),
                    sliver: const SliverToBoxAdapter(child: _PromoBanner()),
                  ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(pad, 24, pad, 12),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _category?.label ?? 'Todos os produtos',
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          plural(products.length, 'item', 'itens'),
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ),
                if (products.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyState(
                      icon: Icons.search_off,
                      title: 'Nada encontrado',
                      message: 'Tente buscar por outro nome ou escolha outra categoria.',
                      actionLabel: 'Limpar filtros',
                      onAction: () {
                        _search.clear();
                        setState(() {
                          _query = '';
                          _category = null;
                        });
                      },
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(pad, 0, pad, 24),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 240,
                        mainAxisExtent: cardHeight,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => ProductCard(product: products[index]),
                        childCount: products.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        avatar: Icon(icon, size: 18),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        shape: const StadiumBorder(),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [scheme.primaryContainer, scheme.tertiaryContainer],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Frete grátis',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Em compras acima de '
                  '${formatPrice(CartController.freeShippingThreshold)}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: scheme.onPrimaryContainer),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Icon(Icons.local_shipping_outlined, size: 48, color: scheme.onPrimaryContainer),
        ],
      ),
    );
  }
}

/// Remove acentos e deixa em minúsculas para a busca ("Orquídea" == "orquidea").
String _normalize(String text) {
  const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const to = 'aaaaaeeeeiiiiooooouuuuc';
  final lower = text.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final char in lower.split('')) {
    final index = from.indexOf(char);
    buffer.write(index >= 0 ? to[index] : char);
  }
  return buffer.toString();
}
