import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/core/formatters.dart';

const Color _starColor = Color(0xFFFFB300);

/// Exibe uma nota de 0 a 5 com estrelas (aceita meia estrela).
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 16});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Nota ${formatRating(rating)} de 5',
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(5, (i) {
            final value = rating - i;
            final icon = value >= 0.75
                ? Icons.star_rounded
                : value >= 0.25
                    ? Icons.star_half_rounded
                    : Icons.star_outline_rounded;
            return Icon(icon, size: size, color: _starColor);
          }),
        ),
      ),
    );
  }
}

/// Estrela + média + (quantidade). Usado nos cards de produto.
class RatingInline extends StatelessWidget {
  const RatingInline({super.key, required this.average, required this.count});

  final double average;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Row(
      children: [
        const Icon(Icons.star_rounded, size: 16, color: _starColor),
        const SizedBox(width: 4),
        if (count == 0)
          Text('Novo', style: muted)
        else ...[
          Text(
            formatRating(average),
            style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(' ($count)', style: muted),
        ],
      ],
    );
  }
}

/// Estrelas clicáveis para o usuário escolher a nota.
class StarRatingInput extends StatelessWidget {
  const StarRatingInput({
    super.key,
    required this.value,
    required this.onChanged,
    this.size = 36,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final double size;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final star = i + 1;
        final filled = star <= value;
        return IconButton(
          tooltip: star == 1 ? '1 estrela' : '$star estrelas',
          iconSize: size,
          visualDensity: VisualDensity.compact,
          onPressed: () => onChanged(star),
          icon: Icon(
            filled ? Icons.star_rounded : Icons.star_outline_rounded,
            color: filled ? _starColor : outline,
          ),
        );
      }),
    );
  }
}

const List<String> ratingLabels = ['Péssimo', 'Ruim', 'Regular', 'Bom', 'Excelente'];
