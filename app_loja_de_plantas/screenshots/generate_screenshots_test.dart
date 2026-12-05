// Gera as capturas de tela usadas no README a partir das telas reais do app.
//
// Uso (dentro da pasta app_loja_de_plantas):
//
//   flutter test screenshots/generate_screenshots_test.dart
//
// As imagens são salvas em docs/screenshots/. Este arquivo fica fora da pasta
// test/ de propósito: o `flutter test` normal não o executa.

import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app_loja_de_plantas/main.dart';

const String _outputDir = 'docs/screenshots';
const Size _phone = Size(390, 844);
const Size _desktop = Size(1280, 800);

final GlobalKey _boundaryKey = GlobalKey();

void main() {
  // Nos testes o Flutter desenha o texto como retângulos; aqui carregamos as
  // fontes reais (Roboto e Material Icons) que vêm junto com o SDK.
  setUpAll(_loadRealFonts);

  _screenshot('01-loja', _phone, Brightness.light, (tester) async {});

  _screenshot('02-loja-escuro', _phone, Brightness.dark, (tester) async {});

  _screenshot('03-produto', _phone, Brightness.light, (tester) async {
    await _openProduct(tester, 'Monstera Deliciosa');
  });

  _screenshot('04-avaliacoes', _phone, Brightness.light, (tester) async {
    await _openProduct(tester, 'Monstera Deliciosa');
    await _scrollToTop(tester, find.text('Avaliações e comentários'));
  });

  _screenshot('05-avaliar', _phone, Brightness.light, (tester) async {
    await _openProduct(tester, 'Monstera Deliciosa');
    await _scrollToTop(tester, find.text('Avaliações e comentários'));
    await tester.tap(find.text('Escrever avaliação'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('5 estrelas'));
    await tester.enterText(find.widgetWithText(TextFormField, 'Seu nome'), 'Ana Clara');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Comentário (opcional)'),
      'Chegou linda e bem embalada. Já está fazendo sucesso na sala!',
    );
    await tester.pumpAndSettle();
  });

  _screenshot('06-carrinho-escuro', _phone, Brightness.dark, (tester) async {
    final addButtons = find.byTooltip('Adicionar ao carrinho');
    await tester.tap(addButtons.at(0));
    await tester.tap(addButtons.at(0));
    await tester.tap(addButtons.at(1));
    await _waitSnackBar(tester);
    await tester.tap(find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Carrinho'),
    ));
  });

  _screenshot('07-desktop-loja', _desktop, Brightness.light, (tester) async {});

  _screenshot('08-desktop-produto', _desktop, Brightness.dark, (tester) async {
    await _openProduct(tester, 'Orquídea Phalaenopsis');
  });
}

/// Monta o app no tamanho/tema pedidos, executa [steps] e salva o PNG.
void _screenshot(
  String name,
  Size logicalSize,
  Brightness brightness,
  Future<void> Function(WidgetTester tester) steps,
) {
  testWidgets(name, (tester) async {
    const pixelRatio = 2.0;
    tester.view.physicalSize = logicalSize * pixelRatio;
    tester.view.devicePixelRatio = pixelRatio;
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    // Mostra as sombras de verdade (nos testes elas vêm desligadas).
    debugDisableShadows = false;
    try {
      await tester.pumpWidget(
        RepaintBoundary(key: _boundaryKey, child: const SuePlantasApp()),
      );
      await tester.pumpAndSettle();
      await steps(tester);
      await tester.pumpAndSettle();
      await _save(tester, name, pixelRatio);
    } finally {
      debugDisableShadows = true;
    }
  });
}

Future<void> _openProduct(WidgetTester tester, String name) async {
  await tester.tap(find.text(name).first);
  await tester.pumpAndSettle();
}

/// Rola a tela até o widget encontrado ficar no topo.
Future<void> _scrollToTop(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(finder, 300, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
  Scrollable.ensureVisible(tester.element(finder), alignment: 0.02);
  await tester.pumpAndSettle();
}

Future<void> _waitSnackBar(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester, String name, double pixelRatio) async {
  await tester.runAsync(() async {
    final boundary =
        _boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: pixelRatio);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    final file = File('$_outputDir/$name.png');
    await file.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
    // ignore: avoid_print
    print('Salvo: ${file.path}');
  });
}

Future<void> _loadRealFonts() async {
  final fontsDir = Directory(
    '${_flutterRoot()}${Platform.pathSeparator}bin${Platform.pathSeparator}cache'
    '${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts',
  );
  if (!fontsDir.existsSync()) {
    throw StateError('Fontes do Flutter não encontradas em ${fontsDir.path}');
  }

  final roboto = FontLoader('Roboto');
  final icons = FontLoader('MaterialIcons');
  for (final file in fontsDir.listSync().whereType<File>()) {
    final fileName = file.uri.pathSegments.last;
    Future<ByteData> data() async =>
        ByteData.view(Uint8List.fromList(await file.readAsBytes()).buffer);
    if (fileName.startsWith('Roboto-')) roboto.addFont(data());
    if (fileName.startsWith('MaterialIcons-Regular')) icons.addFont(data());
  }
  await roboto.load();
  await icons.load();
}

/// Pasta de instalação do Flutter (variável FLUTTER_ROOT ou caminho do executável de testes).
String _flutterRoot() {
  final fromEnv = Platform.environment['FLUTTER_ROOT'];
  if (fromEnv != null && fromEnv.isNotEmpty) return fromEnv;

  final executable = Platform.resolvedExecutable;
  final marker = '${Platform.pathSeparator}bin${Platform.pathSeparator}cache';
  final index = executable.indexOf(marker);
  if (index < 0) {
    throw StateError('Não foi possível encontrar a pasta do Flutter. '
        'Defina a variável de ambiente FLUTTER_ROOT.');
  }
  return executable.substring(0, index);
}
