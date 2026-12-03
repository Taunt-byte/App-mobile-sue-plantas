/// Formata um valor em reais: 1234.5 -> "R$ 1.234,50".
String formatPrice(double value) {
  final parts = value.toStringAsFixed(2).split('.');
  final integer = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < integer.length; i++) {
    if (i > 0 && (integer.length - i) % 3 == 0) buffer.write('.');
    buffer.write(integer[i]);
  }
  return 'R\$ $buffer,${parts[1]}';
}

/// Nota com uma casa decimal e vírgula: 4.25 -> "4,3".
String formatRating(double value) => value.toStringAsFixed(1).replaceAll('.', ',');

String formatDate(DateTime date) =>
    '${_twoDigits(date.day)}/${_twoDigits(date.month)}/${date.year}';

/// "hoje", "ontem", "há 5 dias" ou a data completa.
String relativeDate(DateTime date, {DateTime? now}) {
  final ref = now ?? DateTime.now();
  final days = DateTime(ref.year, ref.month, ref.day)
      .difference(DateTime(date.year, date.month, date.day))
      .inDays;
  if (days <= 0) return 'hoje';
  if (days == 1) return 'ontem';
  if (days < 30) return 'há $days dias';
  return formatDate(date);
}

/// plural(1, 'item', 'itens') -> "1 item"; plural(3, ...) -> "3 itens".
String plural(int count, String singular, String pluralForm) =>
    '$count ${count == 1 ? singular : pluralForm}';

String _twoDigits(int n) => n.toString().padLeft(2, '0');
