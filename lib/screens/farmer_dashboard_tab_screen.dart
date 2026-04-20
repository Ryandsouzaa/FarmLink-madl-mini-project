import 'package:flutter/material.dart';

import '../models/farmer_listing.dart';
import '../models/farmer_order.dart';
import '../theme/app_theme.dart';
import '../services/farmer_orders_service_factory.dart';
import '../services/farmer_wallet_service_factory.dart';
import '../services/inventory_service_factory.dart';
import '../state/farmer_dashboard_controller.dart';
import '../widgets/farmer_side_widgets.dart';
import '../widgets/local_weather_widget.dart';

class FarmerDashboardTabScreen extends StatefulWidget {
  const FarmerDashboardTabScreen({
    super.key,
    required this.userName,
    required this.onOpenOrders,
    required this.onOpenMessages,
    required this.onOpenShop,
  });

  final String userName;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenMessages;
  final VoidCallback onOpenShop;

  @override
  State<FarmerDashboardTabScreen> createState() =>
      _FarmerDashboardTabScreenState();
}

class _FarmerDashboardTabScreenState extends State<FarmerDashboardTabScreen> {
  late final FarmerDashboardController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FarmerDashboardController(
      ordersService: buildFarmerOrdersService(),
      walletService: buildFarmerWalletService(),
      inventoryService: buildInventoryService(),
    );
    _controller.loadDashboard();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _currency(double value) => 'RS ${value.toStringAsFixed(2)}';

  String _listingStatus(FarmerListing listing) {
    return listing.isAvailable ? 'Available' : 'Unavailable';
  }

  Color _listingStatusColor(FarmerListing listing) {
    return listing.isAvailable ? AppColors.primary : const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FarmerAppHeader(userName: widget.userName),
                if (_controller.errorMessage != null) ...<Widget>[
                  const SizedBox(height: 10),
                  _DashboardStatusCard(
                    title: 'Unable to refresh dashboard',
                    message: _controller.errorMessage!,
                    actionLabel: 'Retry',
                    onAction: _controller.loadDashboard,
                  ),
                ],
                const SizedBox(height: 10),
                const LocalWeatherWidget(),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Market Prices',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      if (_controller.isLoading &&
                          _controller.marketListings.isEmpty)
                        const SizedBox(
                          height: 26,
                          child: Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      else if (_controller.marketListings.isEmpty)
                        const Text(
                          'No live listing prices available yet.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textGrey,
                          ),
                        )
                      else
                        ..._controller.marketListings.map((FarmerListing item) {
                          final bool isLast =
                              item == _controller.marketListings.last;
                          return Column(
                            children: <Widget>[
                              _MarketRow(
                                icon: Icons.eco,
                                iconColor: const Color(0xFFF97316),
                                name: item.cropName.trim().isEmpty
                                    ? 'Listing'
                                    : item.cropName,
                                change: _listingStatus(item),
                                changeColor: _listingStatusColor(item),
                                price:
                                    'RS ${item.pricePerKg.toStringAsFixed(0)}/kg',
                              ),
                              if (!isLast)
                                const Divider(color: AppColors.inputBorder),
                            ],
                          );
                        }),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _ActionCard(
                        title: 'Sell Produce',
                        subtitle: 'Add new items',
                        icon: Icons.add,
                        backgroundColor: AppColors.primary,
                        onTap: widget.onOpenShop,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ActionCard(
                        title: 'AI Identify',
                        subtitle: 'Check crop disease',
                        icon: Icons.document_scanner,
                        backgroundColor: const Color(0xFF8B5CF6),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('AI disease identifier currently disabled.')),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: _ActionCard(
                        title: 'Orders',
                        subtitle:
                            '${_controller.pendingOrdersCount} pending orders',
                        icon: Icons.shopping_bag_outlined,
                        backgroundColor: const Color(0xFF2563EB),
                        onTap: widget.onOpenOrders,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child:
                          Container(), // Empty placeholder to keep the aspect ratio identical if wanted
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Financial Summary',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _SummaryBox(
                              label: 'Total Earnings',
                              value: _currency(
                                _controller.walletSummary.totalEarnings,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _SummaryBox(
                              label: 'Pending',
                              value: _currency(
                                _controller.walletSummary.pendingAmount,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Recent Messages',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_controller.isLoading &&
                          _controller.recentMessages.isEmpty)
                        const SizedBox(
                          height: 26,
                          child: Center(
                            child: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      else if (_controller.recentMessages.isEmpty)
                        const Text(
                          'No recent messages yet.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textGrey,
                          ),
                        )
                      else
                        ..._controller.recentMessages.map(
                          (FarmerConversation conversation) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: _MessagePreview(
                              name: conversation.name,
                              message: conversation.preview,
                              onTap: widget.onOpenMessages,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DashboardStatusCard extends StatelessWidget {
  const _DashboardStatusCard({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 6),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _MarketRow extends StatelessWidget {
  const _MarketRow({
    required this.icon,
    required this.iconColor,
    required this.name,
    required this.change,
    required this.changeColor,
    required this.price,
  });

  final IconData icon;
  final Color iconColor;
  final String name;
  final String change;
  final Color changeColor;
  final String price;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                change,
                style: TextStyle(
                  fontSize: 12,
                  color: changeColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Text(
          price,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.backgroundColor,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 84),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 20, color: AppColors.white),
            const SizedBox(height: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: AppColors.white,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 12, color: Color(0xFFE5E7EB)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _MessagePreview extends StatelessWidget {
  const _MessagePreview({
    required this.name,
    required this.message,
    required this.onTap,
  });

  final String name;
  final String message;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFDBEAFE)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.12),
              ),
              child: const Icon(
                Icons.person,
                size: 16,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textDark,
                    ),
                  ),
                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
