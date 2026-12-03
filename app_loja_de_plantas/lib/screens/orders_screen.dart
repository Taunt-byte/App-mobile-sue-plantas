import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/core/formatters.dart';
import 'package:app_loja_de_plantas/core/responsive.dart';
import 'package:app_loja_de_plantas/models/order.dart';
import 'package:app_loja_de_plantas/state/cart_controller.dart';
import 'package:app_loja_de_plantas/state/scope.dart';
import 'package:app_loja_de_plantas/widgets/common.dart';
import 'package:app_loja_de_plantas/widgets/product_image.dart';

/// Histórico de pedidos finalizados.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key, this.onExplore});

  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<CartController>().orders;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meus pedidos'),
        actions: const [ThemeToggleButton(), SizedBox(width: 4)],
      ),
      body: orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Nenhum pedido ainda',
              message: 'Quando você finalizar uma compra, ela aparece aqui.',
              actionLabel: 'Ir para a loja',
              onAction: onExplore,
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                final pad = sidePadding(constraints.maxWidth, maxContent: 800);
                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(pad, 8, pad, 24),
                  itemCount: orders.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _OrderCard(order: orders[index]),
                );
              },
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    Widget line(String label, String value, {bool emphasized = false}) {
      final style = emphasized
          ? theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)
          : theme.textTheme.bodyMedium;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Expanded(child: Text(label, style: style)),
            Text(value, style: style),
          ],
        ),
      );
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: const Icon(Icons.inventory_2_outlined),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                'Pedido #${order.id}',
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              formatPrice(order.total),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
          ],
        ),
        subtitle: Text(
          '${formatDate(order.date)} • ${plural(order.itemCount, 'item', 'itens')} • ${order.payment.label}',
          style: muted,
        ),
        children: [
          for (final orderLine in order.lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: ProductImage(product: orderLine.product, borderRadius: 10),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(orderLine.product.name,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        Text(
                          '${orderLine.quantity} × ${formatPrice(orderLine.product.price)}',
                          style: muted,
                        ),
                      ],
                    ),
                  ),
                  Text(formatPrice(orderLine.total)),
                ],
              ),
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Divider(),
          ),
          line('Subtotal', formatPrice(order.subtotal)),
          line('Frete', order.shipping == 0 ? 'Grátis' : formatPrice(order.shipping)),
          line('Total', formatPrice(order.total), emphasized: true),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 18, color: scheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(child: Text(order.address, style: muted)),
            ],
          ),
        ],
      ),
    );
  }
}
