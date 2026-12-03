import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/core/formatters.dart';
import 'package:app_loja_de_plantas/models/order.dart';
import 'package:app_loja_de_plantas/state/cart_controller.dart';
import 'package:app_loja_de_plantas/state/scope.dart';

/// Abre a finalização da compra e, se confirmada, mostra o pedido gerado.
Future<void> startCheckout(BuildContext context) async {
  final order = await showModalBottomSheet<Order>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => const CheckoutSheet(),
  );
  if (order == null || !context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (_) => OrderConfirmedDialog(order: order),
  );
  if (context.mounted) {
    // Se o carrinho foi aberto a partir de outra tela, volta para o início.
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({super.key});

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  final _formKey = GlobalKey<FormState>();
  final _address = TextEditingController();
  PaymentMethod _payment = PaymentMethod.pix;

  @override
  void dispose() {
    _address.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    final order = context.read<CartController>().checkout(
          payment: _payment,
          address: _address.text.trim(),
        );
    Navigator.pop(context, order);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cart = context.watch<CartController>();

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Finalizar compra',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _address,
                textCapitalization: TextCapitalization.words,
                minLines: 1,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Endereço de entrega',
                  hintText: 'Rua, número, bairro e cidade',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                validator: (value) => (value == null || value.trim().length < 8)
                    ? 'Informe o endereço completo'
                    : null,
              ),
              const SizedBox(height: 20),
              Text('Forma de pagamento', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<PaymentMethod>(
                showSelectedIcon: false,
                segments: [
                  for (final method in PaymentMethod.values)
                    ButtonSegment(
                      value: method,
                      icon: Icon(method.icon),
                      label: Text(method.label),
                    ),
                ],
                selected: {_payment},
                onSelectionChanged: (selection) =>
                    setState(() => _payment = selection.first),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _Line('Subtotal', formatPrice(cart.subtotal)),
                    const SizedBox(height: 6),
                    _Line('Frete', cart.shipping == 0 ? 'Grátis' : formatPrice(cart.shipping)),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(),
                    ),
                    _Line('Total', formatPrice(cart.total), emphasized: true),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: cart.isEmpty ? null : _confirm,
                icon: const Icon(Icons.check_circle_outline),
                label: Text('Confirmar pedido • ${formatPrice(cart.total)}'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value, {this.emphasized = false});

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
}

class OrderConfirmedDialog extends StatelessWidget {
  const OrderConfirmedDialog({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      icon: Icon(
        Icons.check_circle,
        size: 52,
        color: Theme.of(context).colorScheme.primary,
      ),
      title: const Text('Pedido confirmado!'),
      content: Text(
        'Seu pedido #${order.id} de ${formatPrice(order.total)} foi recebido '
        'e será pago via ${order.payment.label}. '
        'Acompanhe tudo na aba Pedidos.',
        textAlign: TextAlign.center,
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Continuar comprando'),
        ),
      ],
    );
  }
}
