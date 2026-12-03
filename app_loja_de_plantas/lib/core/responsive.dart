/// Pontos de quebra (em pixels lógicos) usados para adaptar o layout,
/// seguindo as classes de tamanho do Material 3.
class Breakpoints {
  Breakpoints._();

  /// Abaixo disso: celular em retrato (layout compacto).
  static const double medium = 600;

  /// A partir daqui: tablet / desktop (layouts em duas colunas).
  static const double expanded = 840;

  /// A partir daqui: telas grandes (menu lateral expandido).
  static const double large = 1200;
}

/// Espaçamento lateral do conteúdo. Em telas muito largas o conteúdo
/// fica centralizado com largura máxima [maxContent].
double sidePadding(double width, {double maxContent = 1200}) {
  final base = width < Breakpoints.medium
      ? 16.0
      : width < Breakpoints.expanded
          ? 24.0
          : 32.0;
  final centered = (width - maxContent) / 2;
  return centered > base ? centered : base;
}
