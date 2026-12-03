/// Uma avaliação de produto: nota de 1 a 5 estrelas + comentário opcional.
class Review {
  Review({
    required this.id,
    required this.productId,
    required this.author,
    required this.rating,
    required this.comment,
    required this.date,
    this.isMine = false,
    this.helpfulCount = 0,
    this.markedHelpful = false,
  }) : assert(rating >= 1 && rating <= 5);

  final String id;
  final String productId;
  final String author;
  final int rating;
  final String comment;
  final DateTime date;

  /// Avaliações escritas pelo próprio usuário podem ser excluídas.
  final bool isMine;

  int helpfulCount;
  bool markedHelpful;
}
