import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/core/formatters.dart';
import 'package:app_loja_de_plantas/core/responsive.dart';
import 'package:app_loja_de_plantas/models/cart_item.dart';
import 'package:app_loja_de_plantas/screens/product_details_screen.dart';
import 'package:app_loja_de_plantas/state/cart_controller.dart';
import 'package:app_loja_de_plantas/state/scope.dart';
import 'package:app_loja_de_plantas/widgets/checkout_sheet.dart';
import 'package:app_loja_de_plantas/widgets/common.dart';
import 'package:app_loja_de_plantas/widgets/product_image.dart';

/// Carrinho de compras. No celular o resumo fica fixo embaixo;
/// em telas largas ele vira uma coluna lateral.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key, this.onExplore});

  /// Ação do botão "Explorar a loja" quando o carrinho está vazio.
  final VoidCallback? onExplore;

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Esvaziar carrinho?'),
        content: const Text('Todos os itens serão removidos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Esvaziar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<CartController>().clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrinho'),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () => _confirmClear(context),
              child: const Text('Esvaziar'),
            ),
          const ThemeToggleButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Seu carrinho está vazio',
              message: 'Que tal levar uma plantinha nova para casa?',
              actionLabel: 'Explorar a loja',
              onAction: onExplore ??
                  () {
                    Navigator.of(context).maybePop();
                  },
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final pad = sidePadding(constraints.maxWidth, maxContent: 1100);
                final items = cart.items;

                Widget list(EdgeInsets padding) => ListView.separated(
                      padding: padding,
                      itemCount: items.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) => _DismissibleCartItem(item: items[index]),
                    );

                if (constraints.maxWidth >= Breakpoints.expanded) {
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: pad),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: list(const EdgeInsets.symmetric(vertical: 8))),
                        const SizedBox(width: 24),
                        SizedBox(
                          width: 360,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: scheme.surfaceContainerLow,
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const CartSummary(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(child: list(EdgeInsets.fromLTRB(pad, 8, pad, 16))),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(pad, 16, pad, 16),
                          child: const CartSummary(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class _DismissibleCartItem extends StatelessWidget {
  const _DismissibleCartItem({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(item.product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) => removeWithUndo(context, item),
      child: CartItemTile(item: item),
    );
  }
}

/// Remove o item e oferece "Desfazer".
void removeWithUndo(BuildContext context, CartItem item) {
  final cart = context.read<CartController>();
  final removed = cart.remove(item.product.id);
  if (removed == null) return;
  showAppSnackBar(
    context,
    '${item.product.name} removido',
    action: SnackBarAction(label: 'Desfazer', onPressed: () => cart.restore(removed)),
  );
}

class CartItemTile extends StatelessWidget {
  const CartItemTile({super.key, required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final product = item.product;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => ProductDetailsScreen.open(context, product),
            child: SizedBox(
              width: 76,
              height: 76,
              child: ProductImage(product: product, borderRadius: 14),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remover',
                      visualDensity: VisualDensity.compact,
                      iconSize: 20,
                      onPressed: () => removeWithUndo(context, item),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                Text(
                  '${formatPrice(product.price)} / un.',
                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    QuantitySelector(
                      dense: true,
                      value: item.quantity,
                      onChanged: (value) =>
                          context.read<CartController>().setQuantity(product.id, value),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          formatPrice(item.total),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Subtotal, frete, total e botão de finalizar.
class CartSummary extends StatelessWidget {
  const CartSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cart = context.watch<CartController>();

    Widget line(String label, String value, {bool emphasized = false}) {
      final style = emphasized
          ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)
          : theme.textTheme.bodyMedium;
      return Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (cart.missingForFreeShipping > 0) ...[
          Text(
            'Faltam ${formatPrice(cart.missingForFreeShipping)} para o frete grátis',
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: cart.freeShippingProgress,
              minHeight: 6,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ),
        ] else
          Row(
            children: [
              Icon(Icons.local_shipping_outlined, size: 20, color: scheme.primary),
              const SizedBox(width: 8),
              Text(
                'Você ganhou frete grátis!',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        const SizedBox(height: 16),
        line('Subtotal (${plural(cart.itemCount, 'item', 'itens')})', formatPrice(cart.subtotal)),
        const SizedBox(height: 6),
        line('Frete', cart.shipping == 0 ? 'Grátis' : formatPrice(cart.shipping)),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Divider(),
        ),
        line('Total', formatPrice(cart.total), emphasized: true),
        const SizedBox(height: 16),
        FilledButton.icon(
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: () => startCheckout(context),
          icon: const Icon(Icons.lock_outline),
          label: const Text('Finalizar compra'),
        ),
      ],
    );
  }
}
