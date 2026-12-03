import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:app_loja_de_plantas/models/cart_item.dart';
import 'package:app_loja_de_plantas/models/order.dart';
import 'package:app_loja_de_plantas/models/product.dart';

/// Sistema de compras: carrinho, frete, finalização e histórico de pedidos.
class CartController extends ChangeNotifier {
  static const double freeShippingThreshold = 150;
  static const double shippingFee = 15.90;

  final Map<String, CartItem> _items = {};
  final List<Order> _orders = [];
  int _nextOrderId = 1001;

  List<CartItem> get items => List.unmodifiable(_items.values);

  /// Pedidos do mais recente para o mais antigo.
  List<Order> get orders => List.unmodifiable(_orders.reversed);

  bool get isEmpty => _items.isEmpty;

  int get itemCount => _items.values.fold<int>(0, (sum, i) => sum + i.quantity);

  int quantityOf(String productId) => _items[productId]?.quantity ?? 0;

  double get subtotal => _items.values.fold<double>(0, (sum, i) => sum + i.total);

  double get shipping =>
      (isEmpty || subtotal >= freeShippingThreshold) ? 0 : shippingFee;

  double get total => subtotal + shipping;

  double get missingForFreeShipping =>
      math.max<double>(0, freeShippingThreshold - subtotal);

  double get freeShippingProgress =>
      (subtotal / freeShippingThreshold).clamp(0.0, 1.0).toDouble();

  void add(Product product, {int quantity = 1}) {
    if (quantity <= 0) return;
    final existing = _items[product.id];
    if (existing != null) {
      existing.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product: product, quantity: quantity);
    }
    notifyListeners();
  }

  /// Define a quantidade; zero ou menos remove o item.
  void setQuantity(String productId, int quantity) {
    final item = _items[productId];
    if (item == null) return;
    if (quantity <= 0) {
      _items.remove(productId);
    } else {
      item.quantity = quantity;
    }
    notifyListeners();
  }

  /// Remove o item e o devolve (para permitir "Desfazer").
  CartItem? remove(String productId) {
    final removed = _items.remove(productId);
    if (removed != null) notifyListeners();
    return removed;
  }

  void restore(CartItem item) {
    _items[item.product.id] = item;
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }

  /// Finaliza a compra: gera o pedido, guarda no histórico e esvazia o carrinho.
  Order checkout({required PaymentMethod payment, required String address}) {
    if (isEmpty) throw StateError('O carrinho está vazio.');
    final order = Order(
      id: _nextOrderId++,
      lines: _items.values
          .map((i) => OrderLine(product: i.product, quantity: i.quantity))
          .toList(growable: false),
      subtotal: subtotal,
      shipping: shipping,
      payment: payment,
      address: address,
      date: DateTime.now(),
    );
    _orders.add(order);
    _items.clear();
    notifyListeners();
    return order;
  }
}
