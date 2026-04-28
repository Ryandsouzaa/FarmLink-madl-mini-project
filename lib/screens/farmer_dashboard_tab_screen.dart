import 'package:flutter/material.dart';

import '../models/farmer_order.dart';
import '../models/market_price.dart';
import '../theme/app_theme.dart';
import '../services/farmer_orders_service_factory.dart';
import '../services/farmer_wallet_service_factory.dart';
import '../services/market_price_service_factory.dart';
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
    required this.onOpenWallet,
  });

  final String userName;
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenMessages;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenWallet;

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
      marketPriceService: buildMarketPriceService(),
    );
    _controller.loadDashboard();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _currency(double value) => 'RS ${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FarmerAppHeader(userName: widget.userName),
                if (_controller.errorMessage != null) ...<Widget>[
                  const SizedBox(height: 12),
                  _DashboardStatusCard(
                    title: 'Unable to refresh dashboard',
                    message: _controller.errorMessage!,
                    actionLabel: 'Retry',
                    onAction: _controller.loadDashboard,
                  ),
                ],
                const SizedBox(height: 16),
                const LocalWeatherWidget(),
                const SizedBox(height: 20),
                
                // Quick Actions
                const Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    _QuickAction(
                      icon: Icons.add_circle_outline,
                      label: 'Sell',
                      color: AppColors.primary,
                      onTap: widget.onOpenShop,
                    ),
                    _QuickAction(
                      icon: Icons.shopping_bag_outlined,
                      label: 'Orders',
                      badge: _controller.pendingOrdersCount > 0
                          ? _controller.pendingOrdersCount.toString()
                          : null,
                      color: const Color(0xFF2563EB),
                      onTap: widget.onOpenOrders,
                    ),
                    _QuickAction(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Wallet',
                      color: const Color(0xFF059669),
                      onTap: widget.onOpenWallet,
                    ),
                    _QuickAction(
                      icon: Icons.support_agent,
                      label: 'Support',
                      color: const Color(0xFFD97706),
                      onTap: () {
                        Navigator.pushNamed(context, '/farmer-support');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Financial Summary
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        Color(0xFF047857),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const Text(
                        'Total Earnings',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _currency(_controller.walletSummary.totalEarnings),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.pending_actions, size: 16, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              'Pending: ${_currency(_controller.walletSummary.pendingAmount)}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Live Market Prices
                const Text(
                  'Live Market Prices',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.inputBorder),
                  ),
                  child: _controller.isLoading && _controller.marketPrices.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        )
                      : _controller.marketPrices.isEmpty
                          ? const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Text(
                                'No live prices available yet.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textGrey,
                                ),
                              ),
                            )
                          : Column(
                              children: _controller.marketPrices.map((price) {
                                final bool isLast = price == _controller.marketPrices.last;
                                return Column(
                                  children: [
                                    _MarketPriceRow(price: price),
                                    if (!isLast)
                                      const Divider(
                                        color: AppColors.inputBorder,
                                        height: 24,
                                      ),
                                  ],
                                );
                              }).toList(),
                            ),
                ),
                const SizedBox(height: 24),

                // Recent Messages
                const Text(
                  'Recent Messages',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),
                if (_controller.isLoading && _controller.recentMessages.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  )
                else if (_controller.recentMessages.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: const Center(
                      child: Text(
                        'No recent messages yet.',
                        style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                      ),
                    ),
                  )
                else
                  ..._controller.recentMessages.map(
                    (FarmerConversation conversation) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF991B1B),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(fontSize: 12, color: Color(0xFFB91C1C)),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 8),
            InkWell(
              onTap: onAction,
              child: Text(
                actionLabel!,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF991B1B),
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                ),
                child: Center(
                  child: Icon(icon, color: color, size: 26),
                ),
              ),
              if (badge != null)
                Positioned(
                  top: -4,
                  right: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEF4444),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      badge!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _MarketPriceRow extends StatelessWidget {
  const _MarketPriceRow({required this.price});

  final MarketPrice price;

  @override
  Widget build(BuildContext context) {
    IconData trendIcon;
    Color trendColor;
    String trendSign;

    switch (price.trend) {
      case MarketPriceTrend.up:
        trendIcon = Icons.trending_up;
        trendColor = const Color(0xFF059669);
        trendSign = '+';
        break;
      case MarketPriceTrend.down:
        trendIcon = Icons.trending_down;
        trendColor = const Color(0xFFDC2626);
        trendSign = '-';
        break;
      case MarketPriceTrend.stable:
        trendIcon = Icons.trending_flat;
        trendColor = const Color(0xFF6B7280);
        trendSign = '';
        break;
    }

    return Row(
      children: <Widget>[
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Center(
            child: Icon(Icons.eco_outlined, color: Color(0xFF10B981), size: 20),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                price.cropName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              Row(
                children: [
                  Icon(trendIcon, size: 14, color: trendColor),
                  const SizedBox(width: 4),
                  Text(
                    price.trendPercentage != null
                        ? '$trendSign${price.trendPercentage}%'
                        : 'Stable',
                    style: TextStyle(
                      fontSize: 12,
                      color: trendColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Text(
          'RS ${price.pricePerKg.toStringAsFixed(0)}/kg',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textDark,
          ),
        ),
      ],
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
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.12),
              ),
              child: const Icon(
                Icons.person,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}
