import 'package:flutter/material.dart';

import '../models/customer_order.dart';
import '../services/customer_orders_service.dart';

class CustomerOrdersController extends ChangeNotifier {
  CustomerOrdersController({required CustomerOrdersService ordersService})
    : _ordersService = ordersService;

  final CustomerOrdersService _ordersService;

  List<CustomerOrder> _orders = <CustomerOrder>[];
  CustomerOrdersFilter _selectedFilter = CustomerOrdersFilter.allOrders;
  final Set<String> _reorderingOrderIds = <String>{};

  bool _isLoading = false;
  String? _errorMessage;

  List<CustomerOrder> get orders => List<CustomerOrder>.unmodifiable(_orders);
  CustomerOrdersFilter get selectedFilter => _selectedFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<CustomerOrder> get recentOrders {
    return _orders
        .where((CustomerOrder order) => order.isRecent && _matchesFilter(order))
        .toList(growable: false);
  }

  List<CustomerOrder> get pastOrders {
    return _orders
        .where(
          (CustomerOrder order) => !order.isRecent && _matchesFilter(order),
        )
        .toList(growable: false);
  }

  bool isReordering(String orderId) {
    return _reorderingOrderIds.contains(orderId);
  }

  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await _ordersService.fetchOrders();
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(CustomerOrdersFilter filter) {
    _selectedFilter = filter;
    notifyListeners();
  }

  Future<bool> reorder(CustomerOrder order) async {
    _errorMessage = null;
    _reorderingOrderIds.add(order.orderId);
    notifyListeners();

    try {
      await _ordersService.reorder(order.orderId);
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _reorderingOrderIds.remove(order.orderId);
      notifyListeners();
    }
  }

  Future<bool> submitRating({
    required CustomerOrder order,
    required int rating,
    required String reviewText,
  }) async {
    _errorMessage = null;
    notifyListeners();

    try {
      await _ordersService.submitRating(
        orderId: order.orderId,
        rating: rating,
        reviewText: reviewText,
      );
      
      // Update local state
      final int index = _orders.indexWhere((o) => o.orderId == order.orderId);
      if (index != -1) {
        _orders[index] = _orders[index].copyWith(
          rating: rating,
          reviewText: reviewText,
        );
      }
      
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      notifyListeners();
    }
  }

  bool _matchesFilter(CustomerOrder order) {
    switch (_selectedFilter) {
      case CustomerOrdersFilter.allOrders:
        return true;
      case CustomerOrdersFilter.recent:
        return order.isRecent;
      case CustomerOrdersFilter.delivered:
        return order.status == CustomerOrderStatus.delivered;
      case CustomerOrdersFilter.pending:
        return order.status == CustomerOrderStatus.pending ||
            order.status == CustomerOrderStatus.shipping;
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
