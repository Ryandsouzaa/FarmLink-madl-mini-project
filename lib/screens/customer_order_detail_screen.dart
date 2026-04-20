import 'package:flutter/material.dart';
import '../models/customer_order.dart';
import '../theme/app_theme.dart';

class CustomerOrderDetailScreen extends StatelessWidget {
  const CustomerOrderDetailScreen({super.key, required this.order});

  static const String routeName = '/customer-order-detail';

  final CustomerOrder order;

  @override
  Widget build(BuildContext context) {
    final bool canCancel = order.status == CustomerOrderStatus.pending;
    final bool canReturn = order.status == CustomerOrderStatus.delivered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Details'),
        backgroundColor: AppColors.white,
      ),
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoSection('Order ID', order.orderId),
                _buildInfoSection('Date', order.dateLabel),
                _buildInfoSection(
                  'Total Amount',
                  'RS ${order.totalAmount.toStringAsFixed(2)}',
                ),
                _buildInfoSection('Status', order.status.label),
                if (order.itemName != null)
                  _buildInfoSection('Items', order.itemName!),
                if (order.itemsText != null)
                  _buildInfoSection('Details', order.itemsText!),

                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () {
                    // Simulate downloading invoice
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Downloading Bill...')),
                    );
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('Download Bill'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                  ),
                ),
                if (canCancel) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Order Cancelled Successfully'),
                        ),
                      );
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancel Order'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ],
                if (canReturn) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Return Request Submitted Successfully',
                          ),
                        ),
                      );
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.keyboard_return),
                    label: const Text('Return Order'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      foregroundColor: Colors.orange,
                      side: const BorderSide(color: Colors.orange),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.textGrey,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
