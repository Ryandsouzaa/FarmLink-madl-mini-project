import 'package:flutter/material.dart';

import '../models/farmer_order.dart';
import '../services/farmer_orders_service.dart';

class FarmerOrdersController extends ChangeNotifier {
  FarmerOrdersController({required FarmerOrdersService ordersService})
    : _ordersService = ordersService;

  final FarmerOrdersService _ordersService;

  List<FarmerOrder> _orders = <FarmerOrder>[];
  List<FarmerConversation> _conversations = <FarmerConversation>[];
  final Set<String> _updatingOrderCodes = <String>{};

  bool _isLoadingOrders = false;
  bool _isLoadingMessages = false;
  String? _errorMessage;

  List<FarmerOrder> get orders => List<FarmerOrder>.unmodifiable(_orders);
  List<FarmerConversation> get conversations =>
      List<FarmerConversation>.unmodifiable(_conversations);
  bool get isLoadingOrders => _isLoadingOrders;
  bool get isLoadingMessages => _isLoadingMessages;
  String? get errorMessage => _errorMessage;

  bool isUpdatingOrder(String orderCode) {
    return _updatingOrderCodes.contains(orderCode);
  }

  Future<void> loadOrders() async {
    _isLoadingOrders = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _orders = await _ordersService.fetchOrders();
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoadingOrders = false;
      notifyListeners();
    }
  }

  Future<void> loadMessages() async {
    _isLoadingMessages = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _conversations = await _ordersService.fetchConversations();
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoadingMessages = false;
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus({
    required FarmerOrder order,
    required FarmerOrderStatus status,
  }) async {
    _errorMessage = null;
    _updatingOrderCodes.add(order.orderCode);
    notifyListeners();

    try {
      final FarmerOrder updated = await _ordersService.updateOrderStatus(
        orderCode: order.orderCode,
        status: status,
      );

      final int index = _orders.indexWhere(
        (FarmerOrder item) => item.orderCode == order.orderCode,
      );
      if (index == -1) {
        _errorMessage = 'Order not found';
        return false;
      }

      _orders[index] = updated;
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _updatingOrderCodes.remove(order.orderCode);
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
