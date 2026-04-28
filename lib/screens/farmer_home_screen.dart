import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/farmer_side_widgets.dart';
import 'farmer_dashboard_tab_screen.dart';
import 'farmer_inventory_tab_screen.dart';
import 'farmer_orders_tab_screen.dart';
import 'farmer_profile_tab_screen.dart';
import 'farmer_support_screen.dart';
import 'farmer_analytics_screen.dart';
import 'farmer_wallet_tab_screen.dart';
import 'login_home_screen.dart';

class FarmerHomeScreen extends StatefulWidget {
  const FarmerHomeScreen({super.key});

  static const String routeName = '/farmer-home';

  @override
  State<FarmerHomeScreen> createState() => _FarmerHomeScreenState();
}

class _FarmerHomeScreenState extends State<FarmerHomeScreen> {
  int _currentIndex = 0;
  final List<int> _tabHistory = <int>[0];
  FarmerOrdersView _ordersView = FarmerOrdersView.orders;

  void _openOrders() {
    setState(() {
      _currentIndex = 1;
      _tabHistory.add(1);
      _ordersView = FarmerOrdersView.orders;
    });
  }

  void _openMessages() {
    setState(() {
      _currentIndex = 1;
      _tabHistory.add(1);
      _ordersView = FarmerOrdersView.messages;
    });
  }

  void _openShop() {
    setState(() {
      _currentIndex = 3;
      _tabHistory.add(3);
    });
  }

  void _openWallet() {
    setState(() {
      _currentIndex = 2;
      _tabHistory.add(2);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AuthController auth = context.watch<AuthController>();
    final String farmerName = auth.currentUser?.fullName ?? 'Farmer';
    final String farmName = auth.currentUser?.farmName ?? '';
    final String location = auth.currentUser?.location ?? '';

    final List<Widget> tabs = <Widget>[
      FarmerDashboardTabScreen(
        userName: farmerName,
        onOpenOrders: _openOrders,
        onOpenMessages: _openMessages,
        onOpenShop: _openShop,
        onOpenWallet: _openWallet,
      ),
      FarmerOrdersTabScreen(userName: farmerName, view: _ordersView),
      FarmerWalletTabScreen(userName: farmerName),
      FarmerInventoryTabScreen(userName: farmerName),
      FarmerProfileTabScreen(
        userName: farmerName,
        farmName: farmName,
        location: location,
        onOpenShop: _openShop,
        onOpenAnalytics: () {
          Navigator.pushNamed(context, FarmerAnalyticsScreen.routeName);
        },
        onOpenSupport: () {
          Navigator.pushNamed(context, FarmerSupportScreen.routeName);
        },
        onLogout: () {
          context.read<AuthController>().logout();
          Navigator.pushNamedAndRemoveUntil(
            context,
            LoginHomeScreen.routeName,
            (Route<dynamic> route) => false,
          );
        },
      ),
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
          child: Column(
            children: <Widget>[
              Expanded(
                child: SafeArea(
                  bottom: false,
                  child: IndexedStack(index: _currentIndex, children: tabs),
                ),
              ),
              SafeArea(
                top: false,
                child: FarmerBottomNavigation(
                  currentIndex: _currentIndex,
                  onTap: (int index) {
                    if (_currentIndex != index) {
                      setState(() {
                        _tabHistory.add(index);
                        _currentIndex = index;
                        if (_currentIndex == 1) {
                          _ordersView = FarmerOrdersView.orders;
                        }
                      });
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
