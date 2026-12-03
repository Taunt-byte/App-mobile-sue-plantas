import 'package:flutter/widgets.dart';

/// Disponibiliza um [ChangeNotifier] para os widgets abaixo dele.
///
/// Uma alternativa enxuta ao pacote `provider`, usando apenas o Flutter:
///
/// ```dart
/// final cart = context.watch<CartController>(); // reconstrói ao mudar
/// context.read<CartController>().add(produto);  // só lê (use em callbacks)
/// ```
class Scope<T extends ChangeNotifier> extends InheritedNotifier<T> {
  const Scope({super.key, required T controller, required super.child})
      : super(notifier: controller);
}

extension ScopeContext on BuildContext {
  /// Obtém o controlador e reconstrói este widget sempre que ele mudar.
  T watch<T extends ChangeNotifier>() {
    final scope = dependOnInheritedWidgetOfExactType<Scope<T>>();
    assert(scope != null, 'Nenhum Scope<$T> encontrado acima deste widget.');
    return scope!.notifier!;
  }

  /// Obtém o controlador sem se inscrever para mudanças.
  T read<T extends ChangeNotifier>() {
    final scope = getInheritedWidgetOfExactType<Scope<T>>();
    assert(scope != null, 'Nenhum Scope<$T> encontrado acima deste widget.');
    return scope!.notifier!;
  }
}
