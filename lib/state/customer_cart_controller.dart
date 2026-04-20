import 'package:flutter/material.dart';

import '../models/customer_cart.dart';
import '../models/customer_checkout.dart';
import '../services/customer_cart_service.dart';

class CustomerCartController extends ChangeNotifier {
  CustomerCartController({required CustomerCartService cartService})
    : _cartService = cartService;

  final CustomerCartService _cartService;

  List<CustomerCartItem> _items = <CustomerCartItem>[];
  DeliveryMethod _deliveryMethod = DeliveryMethod.homeDelivery;
  bool _isLoading = false;
  bool _isMutating = false;
  String? _errorMessage;
  String _deliveryAddress = '';

  List<CustomerCartItem> get items =>
      List<CustomerCartItem>.unmodifiable(_items);
  DeliveryMethod get deliveryMethod => _deliveryMethod;
  bool get isLoading => _isLoading;
  bool get isMutating => _isMutating;
  String? get errorMessage => _errorMessage;
  String get deliveryAddress => _deliveryAddress;

  void setDeliveryAddress(String address) {
    _deliveryAddress = address;
    notifyListeners();
  }

  double get subtotal {
    return _items.fold<double>(
      0,
      (double total, CustomerCartItem item) =>
          total + (item.unitPrice * item.quantity),
    );
  }

  double get deliveryFee {
    return _deliveryMethod == DeliveryMethod.homeDelivery ? 250 : 0;
  }

  double get total => subtotal + deliveryFee;

  int get itemCount {
    return _items.fold<int>(
      0,
      (int total, CustomerCartItem item) => total + item.quantity,
    );
  }

  Future<void> loadCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _cartService.fetchItems();
      _deliveryMethod = await _cartService.fetchDeliveryMethod();
    } catch (error) {
      _errorMessage = _mapError(error);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> increaseQuantity(CustomerCartItem item) async {
    return _updateQuantity(item: item, quantity: item.quantity + 1);
  }

  Future<bool> decreaseQuantity(CustomerCartItem item) async {
    if (item.quantity <= 1) {
      return true;
    }
    return _updateQuantity(item: item, quantity: item.quantity - 1);
  }

  Future<bool> _updateQuantity({
    required CustomerCartItem item,
    required int quantity,
  }) async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _cartService.updateItemQuantity(
        itemId: item.id,
        quantity: quantity,
      );
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> removeItem(CustomerCartItem item) async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _cartService.removeItem(item.id);
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> clearCart() async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _cartService.clearCart();
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  Future<bool> setDeliveryMethod(DeliveryMethod method) async {
    _isMutating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _deliveryMethod = await _cartService.setDeliveryMethod(method);
      return true;
    } catch (error) {
      _errorMessage = _mapError(error);
      return false;
    } finally {
      _isMutating = false;
      notifyListeners();
    }
  }

  CustomerCheckoutData buildCheckoutData() {
    final List<CustomerCheckoutLine> lines = _items
        .map(
          (CustomerCartItem item) => CustomerCheckoutLine(
            itemName: item.name,
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            unitLabel: item.unitLabel,
            sellerId: item.seller,
          ),
        )
        .toList(growable: false);

    return CustomerCheckoutData(
      customerName: '',
      customerLocation: _deliveryMethod == DeliveryMethod.homeDelivery
          ? _deliveryAddress
          : 'Pickup from farm',
      lines: lines,
      subtotal: subtotal,
      deliveryFee: _deliveryMethod == DeliveryMethod.homeDelivery
          ? deliveryFee
          : 0.0,
      total: total,
    );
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
