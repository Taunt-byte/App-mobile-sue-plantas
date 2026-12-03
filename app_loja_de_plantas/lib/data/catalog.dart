import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/models/product.dart';
import 'package:app_loja_de_plantas/models/review.dart';

/// Catálogo de exemplo. Para usar uma API, basta substituir esta lista.
const List<Product> catalog = [
  Product(
    id: 'monstera',
    name: 'Monstera Deliciosa',
    category: ProductCategory.plantas,
    price: 89.90,
    oldPrice: 109.90,
    icon: Icons.eco,
    color: Color(0xFF2E7D32),
    description:
        'Folhas grandes e recortadas que deixam qualquer ambiente com cara de selva urbana. '
        'Enviada em vaso plástico de 21 cm, com cerca de 60 cm de altura.',
    highlights: ['Meia-sombra', 'Regar 1x por semana', 'Fácil de cuidar'],
  ),
  Product(
    id: 'echeveria',
    name: 'Suculenta Echeveria',
    category: ProductCategory.plantas,
    price: 19.90,
    icon: Icons.spa,
    color: Color(0xFF7CB342),
    description:
        'Suculenta em formato de rosa, perfeita para mesas e janelas. '
        'Pede pouca água e muita luz.',
    highlights: ['Sol pleno', 'Regar a cada 15 dias', 'Pote 9 cm'],
  ),
  Product(
    id: 'orquidea',
    name: 'Orquídea Phalaenopsis',
    category: ProductCategory.plantas,
    price: 64.90,
    icon: Icons.local_florist,
    color: Color(0xFFAB47BC),
    description:
        'Uma das orquídeas mais fáceis de manter em casa, com floração que dura semanas. '
        'Enviada com hastes e botões.',
    highlights: ['Luz indireta', 'Regar 1x por semana', 'Com flores'],
  ),
  Product(
    id: 'lavanda',
    name: 'Lavanda',
    category: ProductCategory.plantas,
    price: 34.90,
    icon: Icons.local_florist,
    color: Color(0xFF7E57C2),
    description:
        'Perfumada e resistente, atrai polinizadores e pode ser usada para aromatizar a casa.',
    highlights: ['Sol pleno', 'Solo bem drenado', 'Aromática'],
  ),
  Product(
    id: 'vaso-ceramica',
    name: 'Vaso de Cerâmica Fosco',
    category: ProductCategory.vasos,
    price: 49.90,
    icon: Icons.yard,
    color: Color(0xFFBF7B54),
    description:
        'Vaso de cerâmica com acabamento fosco e furo de drenagem. 18 cm de diâmetro.',
    highlights: ['Cerâmica', '18 cm', 'Com furo de drenagem'],
  ),
  Product(
    id: 'vaso-autoirrigavel',
    name: 'Vaso Autoirrigável',
    category: ProductCategory.vasos,
    price: 39.90,
    icon: Icons.water_drop,
    color: Color(0xFF26A69A),
    description:
        'Reservatório de água que mantém a planta hidratada por até 10 dias. Ideal para quem viaja.',
    highlights: ['Plástico reciclado', 'Reservatório 500 ml', '15 cm'],
  ),
  Product(
    id: 'kit-ferramentas',
    name: 'Kit Ferramentas de Jardim',
    category: ProductCategory.ferramentas,
    price: 74.90,
    oldPrice: 89.90,
    icon: Icons.handyman,
    color: Color(0xFF546E7A),
    description:
        'Pá, garfo e transplantador em aço inox com cabo de madeira. Tudo o que você precisa para começar.',
    highlights: ['3 peças', 'Aço inox', 'Cabo de madeira'],
  ),
  Product(
    id: 'regador',
    name: 'Regador 2 L',
    category: ProductCategory.ferramentas,
    price: 32.90,
    icon: Icons.water_drop,
    color: Color(0xFF1E88E5),
    description:
        'Bico longo e removível para regar com precisão, sem encharcar as folhas.',
    highlights: ['2 litros', 'Bico removível', 'Leve'],
  ),
  Product(
    id: 'tesoura-poda',
    name: 'Tesoura de Poda',
    category: ProductCategory.ferramentas,
    price: 45.90,
    icon: Icons.content_cut,
    color: Color(0xFFE53935),
    description:
        'Lâminas afiadas com trava de segurança e mola de retorno para cortes limpos.',
    highlights: ['Trava de segurança', 'Cabo ergonômico', 'Corta até 2 cm'],
  ),
  Product(
    id: 'semente-manjericao',
    name: 'Sementes de Manjericão',
    category: ProductCategory.sementes,
    price: 6.90,
    icon: Icons.grass,
    color: Color(0xFF43A047),
    description:
        'Envelope com cerca de 300 sementes. Germina em 7 a 10 dias e pode ser plantado em vaso.',
    highlights: ['~300 sementes', 'Germina em 7–10 dias', 'Para vaso'],
  ),
  Product(
    id: 'kit-temperos',
    name: 'Kit Sementes de Temperos',
    category: ProductCategory.sementes,
    price: 24.90,
    icon: Icons.grass,
    color: Color(0xFF8D6E63),
    description:
        'Salsinha, cebolinha, coentro, alecrim e orégano para montar sua horta em casa.',
    highlights: ['5 variedades', 'Horta em casa', 'Guia de plantio'],
  ),
  Product(
    id: 'substrato',
    name: 'Substrato Universal 5 kg',
    category: ProductCategory.adubos,
    price: 22.90,
    icon: Icons.landscape,
    color: Color(0xFF6D4C41),
    description:
        'Mistura leve e rica em matéria orgânica para plantio e replantio de vasos.',
    highlights: ['5 kg', 'Pronto para uso', 'Boa drenagem'],
  ),
  Product(
    id: 'adubo-organico',
    name: 'Adubo Orgânico 1 kg',
    category: ProductCategory.adubos,
    price: 18.90,
    icon: Icons.recycling,
    color: Color(0xFF558B2F),
    description:
        'Húmus de minhoca que nutre o solo e estimula o crescimento de folhas e flores.',
    highlights: ['Húmus de minhoca', '1 kg', '100% orgânico'],
  ),
];

/// Avaliações iniciais para o app não abrir vazio.
List<Review> seedReviews() {
  final now = DateTime.now();
  DateTime daysAgo(int days) => now.subtract(Duration(days: days));

  var id = 0;
  Review review(String productId, String author, int rating, String comment,
          int days,
          {int helpful = 0}) =>
      Review(
        id: 'seed-${id++}',
        productId: productId,
        author: author,
        rating: rating,
        comment: comment,
        date: daysAgo(days),
        helpfulCount: helpful,
      );

  return [
    review('monstera', 'Mariana Souza', 5,
        'Chegou muito bem embalada e maior do que eu esperava. Já soltou uma folha nova!', 3,
        helpful: 12),
    review('monstera', 'Rafael Lima', 4,
        'Planta linda, só achei o vaso plástico simples. Troquei por um de cerâmica.', 12,
        helpful: 4),
    review('monstera', 'Juliana Prado', 5, 'Perfeita para a sala.', 25),
    review('echeveria', 'Carlos Mendes', 5,
        'Pequena e muito saudável. Ótima para presentear.', 6,
        helpful: 3),
    review('echeveria', 'Beatriz Alves', 4, '', 18),
    review('orquidea', 'Fernanda Costa', 5,
        'Veio com vários botões e já abriram três flores. Recomendo!', 2,
        helpful: 8),
    review('orquidea', 'Pedro Henrique', 3,
        'Bonita, mas uma das hastes chegou um pouco torta.', 20),
    review('lavanda', 'Ana Ribeiro', 5, 'O cheiro é maravilhoso.', 9),
    review('vaso-ceramica', 'Lucas Martins', 4,
        'Acabamento bonito. Poderia vir com pratinho.', 15,
        helpful: 2),
    review('vaso-autoirrigavel', 'Camila Rocha', 5,
        'Viajei por uma semana e a planta ficou ótima.', 4,
        helpful: 6),
    review('kit-ferramentas', 'Thiago Nunes', 5,
        'Ferramentas firmes, nada de plástico. Vale muito a pena na promoção.', 7,
        helpful: 5),
    review('kit-ferramentas', 'Patrícia Gomes', 4, 'Bom kit para iniciantes.', 30),
    review('regador', 'Gabriel Teixeira', 4, 'Bico longo ajuda bastante.', 11),
    review('tesoura-poda', 'Renata Dias', 5, 'Corta galhos com facilidade.', 5),
    review('semente-manjericao', 'Bruno Carvalho', 5,
        'Germinaram quase todas em uma semana.', 14,
        helpful: 9),
    review('semente-manjericao', 'Larissa Pinto', 2,
        'Poucas germinaram, talvez tenha sido o frio.', 22),
    review('substrato', 'Eduardo Freitas', 4, 'Solto e cheiroso, bom custo-benefício.', 10),
  ];
}
