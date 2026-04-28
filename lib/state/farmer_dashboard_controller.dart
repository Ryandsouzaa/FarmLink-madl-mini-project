import 'package:flutter/material.dart';

import '../models/farmer_order.dart';
import '../models/farmer_wallet.dart';
import '../models/market_price.dart';
import '../services/farmer_orders_service.dart';
import '../services/farmer_wallet_service.dart';
import '../services/market_price_service.dart';

class FarmerDashboardController extends ChangeNotifier {
  FarmerDashboardController({
    required FarmerOrdersService ordersService,
    required FarmerWalletService walletService,
    required MarketPriceService marketPriceService,
  }) : _ordersService = ordersService,
       _walletService = walletService,
       _marketPriceService = marketPriceService;

  final FarmerOrdersService _ordersService;
  final FarmerWalletService _walletService;
  final MarketPriceService _marketPriceService;

  bool _isLoading = false;
  String? _errorMessage;
  int _pendingOrdersCount = 0;
  FarmerWalletSummary _walletSummary = const FarmerWalletSummary(
    totalEarnings: 0,
    pendingAmount: 0,
  );
  List<FarmerConversation> _recentMessages = <FarmerConversation>[];
  List<MarketPrice> _marketPrices = <MarketPrice>[];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get pendingOrdersCount => _pendingOrdersCount;
  FarmerWalletSummary get walletSummary => _walletSummary;
  List<FarmerConversation> get recentMessages =>
      List<FarmerConversation>.unmodifiable(_recentMessages);
  List<MarketPrice> get marketPrices =>
      List<MarketPrice>.unmodifiable(_marketPrices);

  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<dynamic> result = await Future.wait<dynamic>(<Future<dynamic>>[
        _ordersService.fetchOrders(),
        _ordersService.fetchConversations(),
        _walletService.fetchSummary(),
        _marketPriceService.fetchLiveMarketPrices(),
      ]);

      final List<FarmerOrder> orders = result[0] as List<FarmerOrder>;
      final List<FarmerConversation> conversations =
          result[1] as List<FarmerConversation>;
      final FarmerWalletSummary summary = result[2] as FarmerWalletSummary;
      final List<MarketPrice> prices = result[3] as List<MarketPrice>;

      _pendingOrdersCount = orders
          .where((FarmerOrder item) => item.status == FarmerOrderStatus.pending)
          .length;
      _recentMessages = conversations.take(2).toList(growable: false);
      _walletSummary = summary;
      _marketPrices = prices.take(4).toList(growable: false);
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  String _mapError(Object error) {
    if (error is StateError) {
      return error.message;
    }
    return 'Something went wrong. Please try again.';
  }
}
