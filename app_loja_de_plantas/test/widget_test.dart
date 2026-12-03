import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_loja_de_plantas/main.dart';
import 'package:app_loja_de_plantas/screens/shop_screen.dart';

/// Simula a tela de um celular (360 x 800).
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('abre a loja e adiciona um produto ao carrinho', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const SuePlantasApp());

    expect(find.text('Sue Plantas'), findsWidgets);
    expect(find.text('Monstera Deliciosa'), findsOneWidget);

    await tester.tap(find.byTooltip('Adicionar ao carrinho').first);
    await tester.pump();

    expect(find.text('Monstera Deliciosa adicionado ao carrinho'), findsOneWidget);
    expect(find.text('1'), findsWidgets); // contador do carrinho

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('alterna entre tema claro e escuro', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const SuePlantasApp());

    Brightness current() =>
        Theme.of(tester.element(find.byType(ShopScreen))).brightness;

    expect(current(), Brightness.light);

    await tester.tap(find.byTooltip('Usar tema escuro').first);
    await tester.pumpAndSettle();

    expect(current(), Brightness.dark);
  });

  testWidgets('usa menu lateral em telas largas', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SuePlantasApp());

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('filtra produtos pela busca', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(const SuePlantasApp());

    await tester.enterText(find.byType(TextField), 'orquidea');
    await tester.pumpAndSettle();

    expect(find.text('Orquídea Phalaenopsis'), findsOneWidget);
    expect(find.text('Monstera Deliciosa'), findsNothing);
  });
}
