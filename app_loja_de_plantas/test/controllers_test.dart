import 'package:flutter_test/flutter_test.dart';

import 'package:app_loja_de_plantas/core/formatters.dart';
import 'package:app_loja_de_plantas/data/catalog.dart';
import 'package:app_loja_de_plantas/models/order.dart';
import 'package:app_loja_de_plantas/state/cart_controller.dart';
import 'package:app_loja_de_plantas/state/review_controller.dart';

void main() {
  final monstera = catalog.firstWhere((p) => p.id == 'monstera'); // R$ 89,90
  final semente = catalog.firstWhere((p) => p.id == 'semente-manjericao'); // R$ 6,90

  group('CartController', () {
    test('soma itens e cobra frete abaixo do mínimo', () {
      final cart = CartController()
        ..add(monstera)
        ..add(semente, quantity: 2);

      expect(cart.itemCount, 3);
      expect(cart.subtotal, closeTo(103.70, 0.001));
      expect(cart.shipping, CartController.shippingFee);
      expect(cart.total, closeTo(119.60, 0.001));
    });

    test('frete grátis a partir de R\$ 150', () {
      final cart = CartController()..add(monstera, quantity: 2);
      expect(cart.shipping, 0);
      expect(cart.missingForFreeShipping, 0);
    });

    test('quantidade zero remove o item e restore desfaz', () {
      final cart = CartController()..add(monstera);
      final item = cart.items.first;
      cart.setQuantity(monstera.id, 0);
      expect(cart.isEmpty, isTrue);
      cart.restore(item);
      expect(cart.quantityOf(monstera.id), 1);
    });

    test('checkout gera pedido e esvazia o carrinho', () {
      final cart = CartController()..add(monstera);
      final order = cart.checkout(payment: PaymentMethod.pix, address: 'Rua das Flores, 10');

      expect(order.id, 1001);
      expect(order.total, closeTo(105.80, 0.001));
      expect(cart.isEmpty, isTrue);
      expect(cart.orders, [order]);
      expect(() => cart.checkout(payment: PaymentMethod.pix, address: 'x'), throwsStateError);
    });
  });

  group('ReviewController', () {
    test('calcula média e distribuição', () {
      final reviews = ReviewController()
        ..add(productId: 'p', author: 'Ana', rating: 5)
        ..add(productId: 'p', author: 'Bia', rating: 3, comment: '  Bom  ');

      expect(reviews.countFor('p'), 2);
      expect(reviews.averageFor('p'), 4);
      expect(reviews.distributionFor('p'), [0, 0, 1, 0, 1]);
      expect(reviews.reviewsFor('p').map((r) => r.comment), contains('Bom'));
    });

    test('rejeita nota fora de 1 a 5', () {
      expect(
        () => ReviewController().add(productId: 'p', author: 'Ana', rating: 6),
        throwsArgumentError,
      );
    });

    test('só remove avaliações próprias', () {
      final reviews = ReviewController(seedReviews());
      final seeded = reviews.reviewsFor('monstera').first;
      reviews.remove(seeded.id);
      expect(reviews.countFor('monstera'), 3);

      final mine = reviews.add(productId: 'monstera', author: 'Eu', rating: 4);
      reviews.remove(mine.id);
      expect(reviews.countFor('monstera'), 3);
    });

    test('marca e desmarca como útil', () {
      final reviews = ReviewController(seedReviews());
      final review = reviews.reviewsFor('monstera').first;
      final before = review.helpfulCount;

      reviews.toggleHelpful(review.id);
      expect(review.helpfulCount, before + 1);
      reviews.toggleHelpful(review.id);
      expect(review.helpfulCount, before);
    });
  });

  group('formatters', () {
    test('formata preço em reais', () {
      expect(formatPrice(1234.5), r'R$ 1.234,50');
      expect(formatPrice(6.9), r'R$ 6,90');
    });
  });
}
