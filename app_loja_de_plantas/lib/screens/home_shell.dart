import 'package:flutter/material.dart';

import 'package:app_loja_de_plantas/core/responsive.dart';
import 'package:app_loja_de_plantas/screens/cart_screen.dart';
import 'package:app_loja_de_plantas/screens/orders_screen.dart';
import 'package:app_loja_de_plantas/screens/shop_screen.dart';
import 'package:app_loja_de_plantas/widgets/common.dart';

/// Estrutura principal com navegação adaptativa:
/// - celular: barra de navegação inferior;
/// - tablet: menu lateral (NavigationRail);
/// - telas grandes: menu lateral expandido com rótulos.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final pages = IndexedStack(
      index: _index,
      children: [
        const ShopScreen(),
        CartScreen(onExplore: () => _goTo(0)),
        OrdersScreen(onExplore: () => _goTo(0)),
      ],
    );

    if (width < Breakpoints.medium) {
      return Scaffold(
        body: pages,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _goTo,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.storefront_outlined),
              selectedIcon: Icon(Icons.storefront),
              label: 'Loja',
            ),
            NavigationDestination(
              icon: CartBadgeIcon(),
              selectedIcon: CartBadgeIcon(selected: true),
              label: 'Carrinho',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Pedidos',
            ),
          ],
        ),
      );
    }

    final extended = width >= Breakpoints.large;
    return Scaffold(
      body: Row(
        children: [
          SafeArea(
            right: false,
            child: NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: _goTo,
              extended: extended,
              labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Icon(
                  Icons.local_florist,
                  size: 32,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront),
                  label: Text('Loja'),
                ),
                NavigationRailDestination(
                  icon: CartBadgeIcon(),
                  selectedIcon: CartBadgeIcon(selected: true),
                  label: Text('Carrinho'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.receipt_long_outlined),
                  selectedIcon: Icon(Icons.receipt_long),
                  label: Text('Pedidos'),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: pages),
        ],
      ),
    );
  }
}
