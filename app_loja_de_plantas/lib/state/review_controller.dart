import 'package:flutter/foundation.dart';

import 'package:app_loja_de_plantas/models/review.dart';

/// Sistema de avaliações (nota em estrelas) e comentários dos produtos.
class ReviewController extends ChangeNotifier {
  ReviewController([Iterable<Review> initial = const []]) {
    _reviews.addAll(initial);
  }

  final List<Review> _reviews = [];
  int _sequence = 0;

  Iterable<Review> _of(String productId) =>
      _reviews.where((r) => r.productId == productId);

  /// Avaliações do produto, das mais recentes para as mais antigas.
  List<Review> reviewsFor(String productId) {
    final list = _of(productId).toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  int countFor(String productId) => _of(productId).length;

  double averageFor(String productId) {
    final list = _of(productId);
    if (list.isEmpty) return 0;
    return list.fold<int>(0, (sum, r) => sum + r.rating) / list.length;
  }

  /// Quantidade de avaliações por nota. Índice 0 = 1 estrela ... 4 = 5 estrelas.
  List<int> distributionFor(String productId) {
    final distribution = List<int>.filled(5, 0);
    for (final review in _of(productId)) {
      distribution[review.rating - 1]++;
    }
    return distribution;
  }

  Review add({
    required String productId,
    required String author,
    required int rating,
    String comment = '',
  }) {
    if (rating < 1 || rating > 5) {
      throw ArgumentError.value(rating, 'rating', 'deve estar entre 1 e 5');
    }
    final review = Review(
      id: 'local-${_sequence++}',
      productId: productId,
      author: author.trim(),
      rating: rating,
      comment: comment.trim(),
      date: DateTime.now(),
      isMine: true,
    );
    _reviews.add(review);
    notifyListeners();
    return review;
  }

  /// Só é possível excluir as próprias avaliações.
  void remove(String reviewId) {
    final before = _reviews.length;
    _reviews.removeWhere((r) => r.id == reviewId && r.isMine);
    if (_reviews.length != before) notifyListeners();
  }

  /// Marca/desmarca uma avaliação de outra pessoa como "útil".
  void toggleHelpful(String reviewId) {
    for (final review in _reviews) {
      if (review.id != reviewId) continue;
      if (review.isMine) return;
      review.markedHelpful = !review.markedHelpful;
      review.helpfulCount += review.markedHelpful ? 1 : -1;
      notifyListeners();
      return;
    }
  }
}
