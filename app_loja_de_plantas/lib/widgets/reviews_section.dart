import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/core/formatters.dart';
import 'package:app_loja_de_plantas/models/product.dart';
import 'package:app_loja_de_plantas/models/review.dart';
import 'package:app_loja_de_plantas/state/review_controller.dart';
import 'package:app_loja_de_plantas/state/scope.dart';
import 'package:app_loja_de_plantas/widgets/common.dart';
import 'package:app_loja_de_plantas/widgets/rating.dart';
import 'package:app_loja_de_plantas/widgets/review_form.dart';

/// Seção de avaliações e comentários da tela de detalhes.
class ReviewsSection extends StatelessWidget {
  const ReviewsSection({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ReviewController>();
    final reviews = controller.reviewsFor(product.id);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Avaliações e comentários',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        RatingSummary(
          average: controller.averageFor(product.id),
          count: reviews.length,
          distribution: controller.distributionFor(product.id),
          onWrite: () => showReviewForm(context, product),
        ),
        const SizedBox(height: 8),
        if (reviews.isEmpty)
          const EmptyState(
            icon: Icons.rate_review_outlined,
            title: 'Nenhuma avaliação ainda',
            message: 'Seja a primeira pessoa a contar o que achou deste produto.',
          )
        else
          for (var i = 0; i < reviews.length; i++) ...[
            if (i > 0) const Divider(),
            ReviewTile(review: reviews[i]),
          ],
      ],
    );
  }
}

/// Média geral, total de avaliações e barras por número de estrelas.
class RatingSummary extends StatelessWidget {
  const RatingSummary({
    super.key,
    required this.average,
    required this.count,
    required this.distribution,
    required this.onWrite,
  });

  final double average;
  final int count;
  final List<int> distribution;
  final VoidCallback onWrite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final overview = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count == 0 ? '–' : formatRating(average),
          style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        RatingStars(rating: average, size: 20),
        const SizedBox(height: 4),
        Text(
          plural(count, 'avaliação', 'avaliações'),
          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );

    final bars = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 5; star >= 1; star--)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                SizedBox(width: 12, child: Text('$star', style: theme.textTheme.bodySmall)),
                const Icon(Icons.star_rounded, size: 14, color: Color(0xFFFFB300)),
                const SizedBox(width: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: count == 0 ? 0 : distribution[star - 1] / count,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 24,
                  child: Text(
                    '${distribution[star - 1]}',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 380) {
                return Row(
                  children: [
                    SizedBox(width: 120, child: overview),
                    const SizedBox(width: 20),
                    Expanded(child: bars),
                  ],
                );
              }
              return Column(children: [overview, const SizedBox(height: 16), bars]);
            },
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: onWrite,
            icon: const Icon(Icons.rate_review_outlined),
            label: const Text('Escrever avaliação'),
          ),
        ],
      ),
    );
  }
}

/// Um comentário/avaliação na lista.
class ReviewTile extends StatelessWidget {
  const ReviewTile({super.key, required this.review});

  final Review review;

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir avaliação?'),
        content: const Text('Seu comentário e sua nota serão removidos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<ReviewController>().remove(review.id);
      showAppSnackBar(context, 'Avaliação excluída');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final initial = review.author.isEmpty ? '?' : review.author[0].toUpperCase();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor:
                    review.isMine ? scheme.primary : scheme.primaryContainer,
                foregroundColor:
                    review.isMine ? scheme.onPrimary : scheme.onPrimaryContainer,
                child: Text(initial),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            review.author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (review.isMine) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              'Você',
                              style: theme.textTheme.labelSmall
                                  ?.copyWith(color: scheme.onSecondaryContainer),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        RatingStars(rating: review.rating.toDouble(), size: 14),
                        const SizedBox(width: 8),
                        Text(
                          relativeDate(review.date),
                          style: theme.textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (review.isMine)
                IconButton(
                  tooltip: 'Excluir avaliação',
                  onPressed: () => _confirmDelete(context),
                  icon: const Icon(Icons.delete_outline),
                ),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(review.comment, style: theme.textTheme.bodyMedium?.copyWith(height: 1.45)),
          ],
          if (!review.isMine) ...[
            const SizedBox(height: 4),
            TextButton.icon(
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                foregroundColor:
                    review.markedHelpful ? scheme.primary : scheme.onSurfaceVariant,
              ),
              onPressed: () => context.read<ReviewController>().toggleHelpful(review.id),
              icon: Icon(
                review.markedHelpful ? Icons.thumb_up : Icons.thumb_up_outlined,
                size: 18,
              ),
              label: Text(
                review.helpfulCount > 0 ? 'Útil (${review.helpfulCount})' : 'Útil',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
