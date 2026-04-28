import 'package:flutter/material.dart';

import '../models/farmer_order.dart';
import '../services/farmer_orders_service_factory.dart';
import '../state/farmer_orders_controller.dart';
import '../theme/app_theme.dart';
import '../utils/invoice_generator.dart';
import '../widgets/farmer_side_widgets.dart';
import 'farmer_order_detail_screen.dart';
import 'farmer_support_screen.dart';

enum FarmerOrdersView { orders, messages }

class FarmerOrdersTabScreen extends StatefulWidget {
  const FarmerOrdersTabScreen({
    super.key,
    required this.userName,
    required this.view,
  });

  final String userName;
  final FarmerOrdersView view;

  @override
  State<FarmerOrdersTabScreen> createState() => _FarmerOrdersTabScreenState();
}

class _FarmerOrdersTabScreenState extends State<FarmerOrdersTabScreen> {
  late final FarmerOrdersController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FarmerOrdersController(
      ordersService: buildFarmerOrdersService(),
    );
    _loadCurrentView();
  }

  @override
  void didUpdateWidget(covariant FarmerOrdersTabScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.view != widget.view) {
      _loadCurrentView();
    }
  }

  void _loadCurrentView() {
    if (widget.view == FarmerOrdersView.messages) {
      _controller.loadMessages();
      return;
    }

    _controller.loadOrders();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        if (widget.view == FarmerOrdersView.messages) {
          return _buildMessages();
        }
        return _buildOrders();
      },
    );
  }

  Widget _buildOrders() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            FarmerAppHeader(userName: widget.userName),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.inputBorder),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Container(
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: const Row(
                        children: <Widget>[
                          Text(
                            'Sort by Date',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Spacer(),
                          Icon(Icons.keyboard_arrow_down, size: 18),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: const Icon(Icons.filter_alt, size: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (_controller.isLoadingOrders && _controller.orders.isEmpty)
              const _OrdersStatusCard(
                title: 'Loading orders...',
                message: 'Please wait while we fetch your latest orders.',
                showLoader: true,
              )
            else if (_controller.errorMessage != null &&
                _controller.orders.isEmpty)
              _OrdersStatusCard(
                title: 'Unable to load orders',
                message: _controller.errorMessage!,
                actionLabel: 'Retry',
                onAction: _controller.loadOrders,
              )
            else
              ..._controller.orders.map((FarmerOrder order) {
                final _StatusUi statusUi = _statusUi(order.status);
                return InkWell(
                  onTap: () => _openOrderDetail(context, order),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              order.buyerName,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            const Spacer(),
                            FarmerTag(
                              label: statusUi.label,
                              background: statusUi.background,
                              foreground: statusUi.foreground,
                            ),
                          ],
                        ),
                        Text(
                          'Order ${order.orderCode}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textGrey,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _InfoRow(
                          label: 'Quantity:',
                          value: '${order.quantityKg} kg',
                        ),
                        const SizedBox(height: 3),
                        _InfoRow(
                          label: 'Total Price:',
                          value: 'RS ${order.totalPrice.toStringAsFixed(0)}',
                        ),
                        const SizedBox(height: 3),
                        _InfoRow(label: 'Ordered on:', value: order.orderedOn),
                        const SizedBox(height: 10),
                        _buildOrderActions(context, order),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderActions(BuildContext context, FarmerOrder order) {
    final bool isUpdating = _controller.isUpdatingOrder(order.orderCode);

    if (order.status == FarmerOrderStatus.pending) {
      return Row(
        children: <Widget>[
          Expanded(
            child: SizedBox(
              height: 38,
              child: ElevatedButton(
                onPressed: isUpdating
                    ? null
                    : () => _updateOrderStatus(
                        order: order,
                        status: FarmerOrderStatus.processing,
                      ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(isUpdating ? 'Updating...' : 'Accept'),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 38,
              child: OutlinedButton(
                onPressed: isUpdating ? null : () => _confirmRejectOrder(order),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFEF4444)),
                  foregroundColor: const Color(0xFFEF4444),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('Reject'),
              ),
            ),
          ),
        ],
      );
    }

    if (order.status == FarmerOrderStatus.rejected) {
      return Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: () => _openSupport(context),
          child: const Text('Need Help?'),
        ),
      );
    }

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            InkWell(
              onTap: () {
                InvoiceGenerator.generateAndPrintInvoice(order);
              },
              borderRadius: BorderRadius.circular(6),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: <Widget>[
                    Icon(Icons.download, color: AppColors.primary, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Download Invoice',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: 108,
              height: 36,
              child: ElevatedButton(
                onPressed: () => _openOrderDetail(context, order),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text('View'),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _openSupport(context),
            child: const Text('Need Help?'),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmRejectOrder(FarmerOrder order) async {
    final bool? shouldReject = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Reject order?'),
          content: Text('Mark order ${order.orderCode} as rejected?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Reject',
                style: TextStyle(color: Color(0xFFDC2626)),
              ),
            ),
          ],
        );
      },
    );

    if (shouldReject != true || !mounted) {
      return;
    }

    await _updateOrderStatus(order: order, status: FarmerOrderStatus.rejected);
  }

  Future<void> _updateOrderStatus({
    required FarmerOrder order,
    required FarmerOrderStatus status,
  }) async {
    final bool success = await _controller.updateOrderStatus(
      order: order,
      status: status,
    );

    if (!mounted || success) {
      return;
    }

    _showErrorSnackBar('Failed to update order status. Please try again.');
  }

  void _openSupport(BuildContext context) {
    Navigator.pushNamed(context, FarmerSupportScreen.routeName);
  }

  void _openOrderDetail(BuildContext context, FarmerOrder order) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FarmerOrderDetailScreen(
          detail: _detailFromOrder(order),
          onUpdateStatus: (FarmerOrderStatus newStatus) async {
            await _updateOrderStatus(order: order, status: newStatus);
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
        ),
      ),
    );
  }

  FarmerOrderDetailData _detailFromOrder(FarmerOrder order) {
    final double subtotal = order.subtotalAmount ?? order.totalPrice;
    final double deliveryFee = order.deliveryFee ?? 0;
    final double discount = order.discount ?? 0;
    final double total =
        order.totalAmount ?? (subtotal + deliveryFee - discount);

    return FarmerOrderDetailData(
      orderCode: order.orderCode,
      status: order.status,
      deliveredOn: order.deliveredOn?.trim().isNotEmpty == true
          ? order.deliveredOn!
          : order.orderedOn,
      deliveryAddress: order.deliveryAddress ?? '',
      items: order.items
          .map(
            (FarmerOrderItemData item) => FarmerOrderItem(
              name: item.name,
              quantityText: item.quantityText,
              amountText: item.amountText,
              imageUrl: item.imageUrl,
            ),
          )
          .toList(growable: false),
      paymentMethod: order.paymentMethod ?? '',
      paymentRef: order.paymentRef ?? '',
      subtotalText: 'RS ${subtotal.toStringAsFixed(2)}',
      deliveryFeeText: 'RS ${deliveryFee.toStringAsFixed(2)}',
      discountText: '-RS ${discount.toStringAsFixed(2)}',
      totalText: 'RS ${total.toStringAsFixed(2)}',
    );
  }

  Widget _buildMessages() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            FarmerAppHeader(userName: widget.userName),
            const SizedBox(height: 10),
            const Text(
              'Message',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            if (_controller.isLoadingMessages &&
                _controller.conversations.isEmpty)
              const _OrdersStatusCard(
                title: 'Loading messages...',
                message: 'Please wait while we fetch your conversations.',
                showLoader: true,
              )
            else if (_controller.errorMessage != null &&
                _controller.conversations.isEmpty)
              _OrdersStatusCard(
                title: 'Unable to load messages',
                message: _controller.errorMessage!,
                actionLabel: 'Retry',
                onAction: _controller.loadMessages,
              )
            else
              ..._controller.conversations.map((FarmerConversation item) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 4,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.12),
                        ),
                        child: item.avatarUrl?.trim().isNotEmpty == true
                            ? ClipOval(
                                child: Image.network(
                                  item.avatarUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) {
                                    return const Icon(
                                      Icons.person,
                                      color: AppColors.primary,
                                    );
                                  },
                                ),
                              )
                            : const Icon(
                                Icons.person,
                                color: AppColors.primary,
                              ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              item.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              item.preview,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Column(
                        children: <Widget>[
                          if (item.unreadCount != null)
                            Container(
                              width: 20,
                              height: 20,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${item.unreadCount}',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          if (item.unreadCount != null)
                            const SizedBox(height: 3),
                          Text(
                            item.time,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  void _showErrorSnackBar(String fallbackMessage) {
    final String message = _controller.errorMessage?.trim().isNotEmpty == true
        ? _controller.errorMessage!
        : fallbackMessage;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    _controller.clearError();
  }

  _StatusUi _statusUi(FarmerOrderStatus status) {
    switch (status) {
      case FarmerOrderStatus.pending:
        return const _StatusUi(
          label: 'Pending',
          background: Color(0xFFFDE68A),
          foreground: Color(0xFF92400E),
        );
      case FarmerOrderStatus.processing:
        return const _StatusUi(
          label: 'Processing',
          background: Color(0xFFD1FAE5),
          foreground: AppColors.primary,
        );
      case FarmerOrderStatus.shipped:
        return const _StatusUi(
          label: 'Shipped',
          background: Color(0xFFD1FAE5),
          foreground: AppColors.primary,
        );
      case FarmerOrderStatus.rejected:
        return const _StatusUi(
          label: 'Rejected',
          background: Color(0xFFFEE2E2),
          foreground: Color(0xFFDC2626),
        );
    }
  }
}

class _OrdersStatusCard extends StatelessWidget {
  const _OrdersStatusCard({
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}

class _StatusUi {
  const _StatusUi({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;
}
