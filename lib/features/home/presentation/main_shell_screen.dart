import 'package:flutter/material.dart';

import '../../cart/data/mock_data.dart';
import '../../cart/presentation/cart_screen.dart';
import '../../catalog/presentation/categories_screen.dart';
import '../../../core/widgets/glass_nav_bar.dart';
import '../../orders/presentation/orders_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../presentation/home_screen.dart';

/// Hosts the five bottom-navigation tabs and keeps their state alive.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _index = widget.initialIndex;

  static const List<Widget> _tabs = <Widget>[
    HomeScreen(),
    CategoriesScreen(),
    CartScreen(),
    OrdersScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: GlassNavBar(
        selectedIndex: _index,
        cartCount: cartItemCount(mockCartLines()),
        onDestinationSelected: (int value) => setState(() => _index = value),
      ),
    );
  }
}
