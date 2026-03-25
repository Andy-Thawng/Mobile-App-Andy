import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'screens/products_screen.dart';
import 'screens/suppliers_screen.dart';
import 'screens/sales_screen.dart';
import 'screens/reports_screen.dart';

class AppRouter extends StatefulWidget {
  const AppRouter({super.key});

  @override
  State<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends State<AppRouter> {
  int _index = 0;

  final _pages = const [
    ProductsScreen(),
    SuppliersScreen(),
    SalesScreen(),
    ReportsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Navigator(
        onGenerateRoute: (_) => MaterialPageRoute(
          builder: (_) => _pages[_index],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 70,
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        indicatorColor: cs.primaryContainer.withOpacity(.7),
        backgroundColor: cs.surface,
        destinations: const [
          NavigationDestination(
            icon: FaIcon(FontAwesomeIcons.boxOpen),
            selectedIcon: FaIcon(
              FontAwesomeIcons.boxOpen,
              color: Colors.blueAccent,
            ),
            label: 'Products',
          ),
          NavigationDestination(
            icon: FaIcon(FontAwesomeIcons.truckField),
            selectedIcon: FaIcon(
              FontAwesomeIcons.truckField,
              color: Colors.blueAccent,
            ),
            label: 'Suppliers',
          ),
          NavigationDestination(
            icon: FaIcon(FontAwesomeIcons.cashRegister),
            selectedIcon: FaIcon(
              FontAwesomeIcons.cashRegister,
              color: Colors.blueAccent,
            ),
            label: 'Sales',
          ),
          NavigationDestination(
            icon: FaIcon(FontAwesomeIcons.chartColumn),
            selectedIcon: FaIcon(
              FontAwesomeIcons.chartColumn,
              color: Colors.blueAccent,
            ),
            label: 'Reports',
          ),
        ],
      ),
    );
  }
}
