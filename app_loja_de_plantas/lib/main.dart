import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/core/theme.dart';
import 'package:app_loja_de_plantas/data/catalog.dart';
import 'package:app_loja_de_plantas/screens/home_shell.dart';
import 'package:app_loja_de_plantas/state/cart_controller.dart';
import 'package:app_loja_de_plantas/state/review_controller.dart';
import 'package:app_loja_de_plantas/state/scope.dart';
import 'package:app_loja_de_plantas/state/theme_controller.dart';

void main() {
  runApp(const SuePlantasApp());
}

/// Raiz do app: cria os controladores de estado e os disponibiliza
/// para toda a árvore de widgets por meio de [Scope].
class SuePlantasApp extends StatefulWidget {
  const SuePlantasApp({super.key});

  @override
  State<SuePlantasApp> createState() => _SuePlantasAppState();
}

class _SuePlantasAppState extends State<SuePlantasApp> {
  final _theme = ThemeController();
  final _cart = CartController();
  final _reviews = ReviewController(seedReviews());

  @override
  void dispose() {
    _theme.dispose();
    _cart.dispose();
    _reviews.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scope<ThemeController>(
      controller: _theme,
      child: Scope<CartController>(
        controller: _cart,
        child: Scope<ReviewController>(
          controller: _reviews,
          child: ListenableBuilder(
            listenable: _theme,
            builder: (context, _) => MaterialApp(
              title: 'Sue Plantas',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light(),
              darkTheme: AppTheme.dark(),
              themeMode: _theme.mode,
              home: const HomeShell(),
            ),
          ),
        ),
      ),
    );
  }
}
