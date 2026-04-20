import 'package:flutter/material.dart';
import '../models/farmer_order.dart';
import '../services/farmer_orders_service.dart';

class DailySales {
  DailySales(this.weekday, this.sales);
  final int weekday;
  final double sales;
}

class CropPerformance {
  CropPerformance(this.name, this.quantitySold);
  final String name;
  final int quantitySold;
}

class FarmerAnalyticsController extends ChangeNotifier {
  FarmerAnalyticsController({required FarmerOrdersService ordersService})
    : _ordersService = ordersService;

  final FarmerOrdersService _ordersService;

  bool _isLoading = false;
  String? _errorMessage;

  List<DailySales> _weeklySales = [];
  List<CropPerformance> _topCrops = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<DailySales> get weeklySales =>
      List<DailySales>.unmodifiable(_weeklySales);
  List<CropPerformance> get topCrops =>
      List<CropPerformance>.unmodifiable(_topCrops);

  Future<void> loadAnalytics() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<FarmerOrder> orders = await _ordersService.fetchOrders();

      // Calculate weekly sales
      final now = DateTime.now();
      final DateTime weekAgo = now.subtract(const Duration(days: 7));

      final Map<int, double> salesByWeekday = {
        for (int i = 1; i <= 7; i++) i: 0.0,
      };

      final Map<String, int> cropSales = {};

      for (final order in orders) {
        DateTime orderedDate;
        try {
          orderedDate = DateTime.parse(order.orderedOn);
        } catch (_) {
          orderedDate = DateTime.now();
        }

        if (orderedDate.isAfter(weekAgo) &&
            order.status != FarmerOrderStatus.rejected) {
          salesByWeekday[orderedDate.weekday] =
              (salesByWeekday[orderedDate.weekday] ?? 0.0) +
              (order.totalAmount ?? order.totalPrice);
        }

        if (order.status != FarmerOrderStatus.rejected &&
            order.items.isNotEmpty) {
          for (final item in order.items) {
            final int quantity =
                int.tryParse(
                  item.quantityText.replaceAll(RegExp(r'[^0-9]'), ''),
                ) ??
                1;
            cropSales[item.name] = (cropSales[item.name] ?? 0) + quantity;
          }
        }
      }

      _weeklySales = salesByWeekday.entries
          .map((e) => DailySales(e.key, e.value))
          .toList();
      _weeklySales.sort((a, b) => a.weekday.compareTo(b.weekday));

      final sortedCrops = cropSales.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));

      _topCrops = sortedCrops
          .take(4)
          .map((e) => CropPerformance(e.key, e.value))
          .toList();
    } catch (e) {
      _errorMessage = 'Failed to load analytics: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
