import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/customer_cart.dart';
import '../services/customer_cart_service_factory.dart';
import '../state/customer_cart_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/ai_recipe_widget.dart';
import 'payment_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  static const String routeName = '/cart';

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late final CustomerCartController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CustomerCartController(
      cartService: buildCustomerCartService(),
    );
    _controller.loadCart();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _currency(double value) => 'RS ${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              return Column(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 6, 6, 10),
                    child: Row(
                      children: <Widget>[
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back,
                            color: AppColors.textDark,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Shopping Cart (${_controller.itemCount})',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed:
                              (_controller.items.isEmpty ||
                                  _controller.isMutating)
                              ? null
                              : _confirmClearCart,
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppColors.cardBorder,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (_controller.isLoading &&
                              _controller.items.isEmpty)
                            const _CartStatusCard(
                              title: 'Loading cart...',
                              message:
                                  'Please wait while we fetch your cart items.',
                              showLoader: true,
                            )
                          else if (_controller.errorMessage != null &&
                              _controller.items.isEmpty)
                            _CartStatusCard(
                              title: 'Unable to load cart',
                              message: _controller.errorMessage!,
                              actionLabel: 'Retry',
                              onAction: _controller.loadCart,
                            )
                          else ...<Widget>[
                            ..._controller.items.map((CustomerCartItem item) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _CartItemCard(
                                  item: item,
                                  onDecrease: () => _decrease(item),
                                  onIncrease: () => _increase(item),
                                  onDelete: () => _confirmRemoveItem(item),
                                  currency: _currency,
                                ),
                              );
                            }),
                            const SizedBox(height: 8),
                            const Text(
                              'Delivery Method',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _DeliveryMethodTile(
                              icon: Icons.local_shipping,
                              title: 'Home Delivery',
                              selected:
                                  _controller.deliveryMethod ==
                                  DeliveryMethod.homeDelivery,
                              onTap: () => _setDeliveryMethod(
                                DeliveryMethod.homeDelivery,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _DeliveryMethodTile(
                              icon: Icons.store,
                              title: 'Pickup from Farm',
                              selected:
                                  _controller.deliveryMethod ==
                                  DeliveryMethod.pickupFromFarm,
                              onTap: () => _setDeliveryMethod(
                                DeliveryMethod.pickupFromFarm,
                              ),
                            ),
                            if (_controller.deliveryMethod ==
                                DeliveryMethod.homeDelivery) ...[
                              const SizedBox(height: 16),
                              const Text(
                                'Delivery Address',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              TextField(
                                decoration: InputDecoration(
                                  hintText: 'Enter your full delivery address',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: const BorderSide(
                                      color: AppColors.inputBorder,
                                    ),
                                  ),
                                  filled: true,
                                  fillColor: AppColors.white,
                                  prefixIcon: const Icon(
                                    Icons.location_on,
                                    color: AppColors.primary,
                                  ),
                                ),
                                maxLines: 2,
                                onChanged: _controller.setDeliveryAddress,
                                controller:
                                    TextEditingController(
                                        text: _controller.deliveryAddress,
                                      )
                                      ..selection = TextSelection.collapsed(
                                        offset:
                                            _controller.deliveryAddress.length,
                                      ),
                              ),
                              const SizedBox(height: 8),
                              OutlinedButton.icon(
                                onPressed: () async {
                                  final address = _controller.deliveryAddress;
                                  final query = address.trim().isEmpty 
                                      ? '' 
                                      : 'api=1&query=${Uri.encodeComponent(address)}';
                                  final uri = Uri.parse('https://www.google.com/maps/search/?$query');
                                  
                                  try {
                                    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
                                      if (mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Could not open map. No supported app found.')),
                                        );
                                      }
                                    }
                                  } catch (e) {
                                    if (mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Could not open map. No supported app found.')),
                                      );
                                    }
                                  }
                                },
                                icon: const Icon(Icons.map),
                                label: const Text('View on Map'),
                              ),
                            ] else ...[
                              const SizedBox(height: 16),
                              const Text(
                                'Pickup Locations',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ..._controller.items
                                  .map(
                                    (item) => Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on,
                                            size: 16,
                                            color: AppColors.textGrey,
                                          ),
                                          const SizedBox(width: 6),
                                          Expanded(
                                            child: Text(
                                              '${item.seller}: ${item.location.isEmpty ? 'Location unavailable' : item.location}',
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: AppColors.textDark,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toSet(),
                            ],
                            const SizedBox(height: 14),
                            AIRecipeWidget(cartItems: _controller.items),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      border: Border(
                        top: BorderSide(color: AppColors.inputBorder),
                      ),
                    ),
                    child: Column(
                      children: <Widget>[
                        _SummaryRow(
                          label: 'Subtotal',
                          value: _currency(_controller.subtotal),
                        ),
                        const SizedBox(height: 6),
                        _SummaryRow(
                          label: 'Delivery Fee',
                          value: _currency(_controller.deliveryFee),
                        ),
                        const SizedBox(height: 8),
                        _SummaryRow(
                          label: 'Total',
                          value: _currency(_controller.total),
                          bold: true,
                        ),
                        const SizedBox(height: 12),
                        PrimaryButton(
                          text: 'Proceed to Checkout',
                          onPressed: _controller.items.isEmpty
                              ? null
                              : _openPayment,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _increase(CustomerCartItem item) async {
    final bool success = await _controller.increaseQuantity(item);
    if (!mounted || success) {
      return;
    }

    _showError('Failed to update quantity. Please try again.');
  }

  Future<void> _decrease(CustomerCartItem item) async {
    final bool success = await _controller.decreaseQuantity(item);
    if (!mounted || success) {
      return;
    }

    _showError('Failed to update quantity. Please try again.');
  }

  Future<void> _remove(CustomerCartItem item) async {
    final bool success = await _controller.removeItem(item);
    if (!mounted || success) {
      return;
    }

    _showError('Failed to remove item. Please try again.');
  }

  Future<void> _confirmRemoveItem(CustomerCartItem item) async {
    if (_controller.isMutating) {
      return;
    }

    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Remove item?'),
          content: Text('Remove "${item.name}" from your cart?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Remove',
                style: TextStyle(color: Color(0xFFDC2626)),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    await _remove(item);
  }

  Future<void> _clearCart() async {
    final bool success = await _controller.clearCart();
    if (!mounted || success) {
      return;
    }

    _showError('Failed to clear cart. Please try again.');
  }

  Future<void> _confirmClearCart() async {
    if (_controller.items.isEmpty || _controller.isMutating) {
      return;
    }

    final bool? shouldClear = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Clear cart?'),
          content: const Text(
            'This will remove all items from your shopping cart.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Clear',
                style: TextStyle(color: Color(0xFFDC2626)),
              ),
            ),
          ],
        );
      },
    );

    if (shouldClear != true || !mounted) {
      return;
    }

    await _clearCart();
  }

  Future<void> _setDeliveryMethod(DeliveryMethod method) async {
    final bool success = await _controller.setDeliveryMethod(method);
    if (!mounted || success) {
      return;
    }

    _showError('Failed to update delivery method. Please try again.');
  }

  void _openPayment() {
    final checkoutData = _controller.buildCheckoutData();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PaymentScreen(checkoutData: checkoutData),
      ),
    );
  }

  void _showError(String fallbackMessage) {
    final String message = _controller.errorMessage?.trim().isNotEmpty == true
        ? _controller.errorMessage!
        : fallbackMessage;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    _controller.clearError();
  }
}

class _CartStatusCard extends StatelessWidget {
  const _CartStatusCard({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.showLoader = false,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (showLoader) ...<Widget>[
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 8),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _CartItemCard extends StatelessWidget {
  const _CartItemCard({
    required this.item,
    required this.onDecrease,
    required this.onIncrease,
    required this.onDelete,
    required this.currency,
  });

  final CustomerCartItem item;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final VoidCallback onDelete;
  final String Function(double value) currency;

  @override
  Widget build(BuildContext context) {
    final double totalPrice = item.unitPrice * item.quantity;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 60,
                  height: 60,
                  child: Image.network(
                    item.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        color: const Color(0xFFE5E7EB),
                        child: const Icon(
                          Icons.image_outlined,
                          color: AppColors.cardBorder,
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      'by ${item.seller}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                    Text(
                      item.location,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.cardBorder,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline,
                  color: AppColors.cardBorder,
                ),
                splashRadius: 18,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Container(
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: onDecrease,
                      icon: const Icon(Icons.remove, size: 16),
                      constraints: const BoxConstraints(
                        minHeight: 30,
                        minWidth: 30,
                      ),
                      splashRadius: 16,
                    ),
                    Text(
                      '${item.quantity}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    IconButton(
                      onPressed: onIncrease,
                      icon: const Icon(Icons.add, size: 16),
                      constraints: const BoxConstraints(
                        minHeight: 30,
                        minWidth: 30,
                      ),
                      splashRadius: 16,
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    '${currency(item.unitPrice)}/${item.unitLabel}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textGrey,
                    ),
                  ),
                  Text(
                    currency(totalPrice),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeliveryMethodTile extends StatelessWidget {
  const _DeliveryMethodTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder),
                color: selected ? const Color(0xFF2563EB) : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            color: AppColors.textGrey,
            fontSize: bold ? 16 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            color: AppColors.textDark,
            fontSize: bold ? 20 : 13,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
