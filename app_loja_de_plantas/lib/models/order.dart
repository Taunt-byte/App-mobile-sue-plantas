import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/models/product.dart';

enum PaymentMethod {
  pix('Pix', Icons.pix),
  card('Cartão', Icons.credit_card),
  boleto('Boleto', Icons.receipt_long_outlined);

  const PaymentMethod(this.label, this.icon);

  final String label;
  final IconData icon;
}

@immutable
class OrderLine {
  const OrderLine({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  double get total => product.price * quantity;
}

@immutable
class Order {
  const Order({
    required this.id,
    required this.lines,
    required this.subtotal,
    required this.shipping,
    required this.payment,
    required this.address,
    required this.date,
  });

  final int id;
  final List<OrderLine> lines;
  final double subtotal;
  final double shipping;
  final PaymentMethod payment;
  final String address;
  final DateTime date;

  double get total => subtotal + shipping;

  int get itemCount => lines.fold<int>(0, (sum, line) => sum + line.quantity);
}
