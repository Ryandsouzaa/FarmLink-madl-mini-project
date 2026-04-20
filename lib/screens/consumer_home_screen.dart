import 'package:flutter/material.dart';

import '../widgets/customer_side_widgets.dart';
import 'cart_screen.dart';
import 'customer_home_tab_screen.dart';
import 'delivery_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import '../theme/app_theme.dart';

class ConsumerHomeScreen extends StatefulWidget {
  const ConsumerHomeScreen({super.key});

  static const String routeName = '/home';

  @override
  State<ConsumerHomeScreen> createState() => _ConsumerHomeScreenState();
}

class _ConsumerHomeScreenState extends State<ConsumerHomeScreen> {
  int _currentIndex = 0;
  final List<int> _tabHistory = <int>[0];

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = <Widget>[
      CustomerHomeTabScreen(
        onOpenCart: () {
          Navigator.pushNamed(context, CartScreen.routeName);
        },
      ),
      const OrdersScreen(),
      const DeliveryScreen(),
      const ProfileScreen(),
    ];

    return PopScope(
      canPop: _tabHistory.length <= 1 && _currentIndex == 0,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          setState(() {
            if (_tabHistory.length > 1) {
               _tabHistory.removeLast();
               _currentIndex = _tabHistory.last;
            } else {
               _currentIndex = 0;
            }
          });
        }
      },
      child: Scaffold(
        body: Container(
          decoration: appBackground,
          child: SafeArea(
            child: Column(
              children: <Widget>[
                Expanded(
                  child: IndexedStack(index: _currentIndex, children: screens),
                ),
                CustomerBottomNavigation(
                  currentIndex: _currentIndex,
                  onTap: (int index) {
                    if (_currentIndex != index) {
                      setState(() {
                        _tabHistory.add(index);
                        _currentIndex = index;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
