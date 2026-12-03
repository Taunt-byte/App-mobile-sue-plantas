import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/models/product.dart';
import 'package:app_loja_de_plantas/state/review_controller.dart';
import 'package:app_loja_de_plantas/state/scope.dart';
import 'package:app_loja_de_plantas/widgets/common.dart';
import 'package:app_loja_de_plantas/widgets/rating.dart';

/// Abre o formulário de avaliação em uma folha inferior.
Future<void> showReviewForm(BuildContext context, Product product) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 560),
    builder: (_) => ReviewForm(product: product),
  );
}

class ReviewForm extends StatefulWidget {
  const ReviewForm({super.key, required this.product});

  final Product product;

  @override
  State<ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<ReviewForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _comment = TextEditingController();
  int _rating = 0;
  bool _showRatingError = false;

  @override
  void dispose() {
    _name.dispose();
    _comment.dispose();
    super.dispose();
  }

  void _submit() {
    final formValid = _formKey.currentState!.validate();
    if (_rating == 0) setState(() => _showRatingError = true);
    if (!formValid || _rating == 0) return;

    context.read<ReviewController>().add(
          productId: widget.product.id,
          author: _name.text,
          rating: _rating,
          comment: _comment.text,
        );
    Navigator.pop(context);
    showAppSnackBar(context, 'Obrigado pela sua avaliação!');
  }

  InputDecoration _decoration(String label, {IconData? icon, String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      alignLabelWithHint: true,
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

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
                'Avaliar produto',
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                widget.product.name,
                style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 20),
              Text('Sua nota', style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Row(
                children: [
                  StarRatingInput(
                    value: _rating,
                    onChanged: (value) => setState(() {
                      _rating = value;
                      _showRatingError = false;
                    }),
                  ),
                  const SizedBox(width: 8),
                  if (_rating > 0)
                    Flexible(
                      child: Text(
                        ratingLabels[_rating - 1],
                        style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary),
                      ),
                    ),
                ],
              ),
              if (_showRatingError)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(
                    'Escolha de 1 a 5 estrelas',
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: _decoration('Seu nome', icon: Icons.person_outline),
                validator: (value) => (value == null || value.trim().length < 2)
                    ? 'Informe seu nome'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _comment,
                minLines: 3,
                maxLines: 5,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                decoration: _decoration(
                  'Comentário (opcional)',
                  hint: 'O que você achou do produto?',
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                onPressed: _submit,
                child: const Text('Publicar avaliação'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
