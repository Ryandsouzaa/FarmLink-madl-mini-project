import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import '../models/customer_delivery.dart';
import '../services/customer_delivery_service_factory.dart';
import '../state/customer_delivery_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/delivery_tracking_map.dart';
import '../widgets/customer_side_widgets.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({super.key});

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  late final CustomerDeliveryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CustomerDeliveryController(
      deliveryService: buildCustomerDeliveryService(),
    );
    _controller.loadTracking();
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
        final CustomerDeliveryTracking? tracking = _controller.tracking;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const CustomerAppHeader(),
                const SizedBox(height: 12),
                if (_controller.trackings.length > 1) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<CustomerDeliveryTracking>(
                        isExpanded: true,
                        value: _controller.trackings.firstWhere(
                            (t) => t.orderCode == tracking?.orderCode,
                            orElse: () => _controller.trackings.first),
                        onChanged: (CustomerDeliveryTracking? newTracking) {
                          if (newTracking != null) {
                            _controller.selectTracking(newTracking);
                          }
                        },
                        items: _controller.trackings
                            .map((CustomerDeliveryTracking t) => DropdownMenuItem<CustomerDeliveryTracking>(
                                  value: t,
                                  child: Text('Order ${t.orderCode} - ${t.statusLabel}'),
                                ))
                            .toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (_controller.isLoading && tracking == null)
                  const _DeliveryStatusCard(
                    title: 'Loading tracking...',
                    message:
                        'Please wait while we fetch your latest delivery updates.',
                    showLoader: true,
                  )
                else if (_controller.errorMessage != null && tracking == null)
                  _DeliveryStatusCard(
                    title: 'Unable to load delivery',
                    message: _controller.errorMessage!,
                    actionLabel: 'Retry',
                    onAction: _controller.loadTracking,
                  )
                else if (tracking != null) ...<Widget>[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              'Order ${tracking.orderCode}',
                              style: const TextStyle(
                                color: Color(0xFF2563EB),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              tracking.statusLabel,
                              style: const TextStyle(
                                color: Color(0xFF2563EB),
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            const Icon(
                              Icons.local_shipping,
                              size: 14,
                              color: AppColors.textGrey,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Estimated delivery: ${tracking.estimatedDeliveryLabel}',
                              style: const TextStyle(
                                color: AppColors.textGrey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Delivery Options',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...DeliveryOption.values.map((DeliveryOption option) {
                    return _OptionTile(
                      icon: _optionIcon(option),
                      text: option.label,
                      selected: tracking.selectedOption == option,
                      onTap: () => _setOption(option),
                    );
                  }),
                  const SizedBox(height: 12),
                  if (tracking.selectedOption == DeliveryOption.selfPickup) ...[
                    const Text(
                      'Pickup Instructions',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Please pickup your order from the farm location.',
                            style: TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 8),
                          if (tracking.destinationAddress != null)
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    tracking.destinationAddress!,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () async {
                              final double? lat = tracking.destinationLat;
                              final double? lng = tracking.destinationLng;
                              if (lat != null && lng != null) {
                                final Uri url = Uri.parse(
                                    'https://www.google.com/maps/search/?api=1&query=$lat,$lng');
                                try {
                                  final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
                                  if (!launched && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Could not open maps. No supported app found.')),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Could not open maps.'),
                                      ),
                                    );
                                  }
                                }
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Location not available.'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.navigation),
                            label: const Text('Navigate to Farm'),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    DeliveryTrackingMap(tracking: tracking),
                    const SizedBox(height: 12),
                    if (tracking.trackingLat != null && tracking.trackingLng != null && tracking.destinationLat != null && tracking.destinationLng != null) ...[
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final double? lat = tracking.trackingLat;
                            final double? lng = tracking.trackingLng;
                            final double? destLat = tracking.destinationLat;
                            final double? destLng = tracking.destinationLng;
                            if (lat == null || lng == null || destLat == null || destLng == null) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Tracking or destination location is missing.')),
                                );
                              }
                              return;
                            }
                            
                            final Uri url = Uri.parse('https://www.google.com/maps/dir/?api=1&origin=$lat,$lng&destination=$destLat,$destLng');
                            try {
                              if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Could not open map navigation.')),
                                  );
                                }
                              }
                            } catch (e) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Could not open map navigation.')),
                                );
                              }
                            }
                          },
                          icon: const Icon(Icons.directions),
                          label: const Text('View Route on Google Maps'),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    const Text(
                      'Tracking Details',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...tracking.timeline.map((DeliveryTrackingEvent event) {
                      return _TimelineItem(
                        title: event.title,
                        subtitle: event.subtitle,
                        color: _eventColor(event.state),
                      );
                    }),
                  ],
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      'Estimated: ${tracking.estimatedDeliveryLabel}',
                      style: const TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ] else
                  const _DeliveryStatusCard(
                    title: 'No delivery updates',
                    message: 'No active delivery is available right now.',
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _setOption(DeliveryOption option) async {
    final bool success = await _controller.setDeliveryOption(option);

    if (!mounted || success) {
      return;
    }

    final String message = _controller.errorMessage?.trim().isNotEmpty == true
        ? _controller.errorMessage!
        : 'Failed to update delivery option. Please try again.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    _controller.clearError();
  }

  IconData _optionIcon(DeliveryOption option) {
    switch (option) {
      case DeliveryOption.selfPickup:
        return Icons.storefront;
      case DeliveryOption.deliveryService:
        return Icons.local_shipping;
      case DeliveryOption.thirdPartyLogistics:
        return Icons.local_shipping_outlined;
    }
  }

  Color _eventColor(DeliveryEventState state) {
    switch (state) {
      case DeliveryEventState.done:
        return AppColors.primary;
      case DeliveryEventState.active:
        return const Color(0xFF3B82F6);
      case DeliveryEventState.pending:
        return AppColors.cardBorder;
    }
  }
}

class _DeliveryStatusCard extends StatelessWidget {
  const _DeliveryStatusCard({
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

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.text,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.inputBorder)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 2),
        dense: true,
        leading: Icon(icon, color: AppColors.textDark, size: 16),
        title: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: AppColors.textDark,
            fontWeight: FontWeight.w500,
          ),
        ),
        trailing: Icon(
          selected ? Icons.radio_button_checked : Icons.chevron_right,
          size: 16,
          color: selected ? AppColors.primary : AppColors.cardBorder,
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  const _TimelineItem({
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            margin: const EdgeInsets.only(top: 5),
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                ),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
