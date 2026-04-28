import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/customer_order.dart';
import '../state/customer_orders_controller.dart';
import '../theme/app_theme.dart';

class CustomerOrderDetailScreen extends StatefulWidget {
  const CustomerOrderDetailScreen({super.key, required this.order});

  static const String routeName = '/customer-order-detail';

  final CustomerOrder order;

  @override
  State<CustomerOrderDetailScreen> createState() => _CustomerOrderDetailScreenState();
}

class _CustomerOrderDetailScreenState extends State<CustomerOrderDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final CustomerOrder order = widget.order;
    final bool canCancel = order.status == CustomerOrderStatus.pending;
    final bool canReturn = order.status == CustomerOrderStatus.delivered;
    final bool isRated = order.rating != null;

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
                if (canReturn && !isRated) ...[
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      _showRatingDialog(context, order);
                    },
                    icon: const Icon(Icons.star_rate),
                    label: const Text('Rate Order'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      backgroundColor: Colors.amber,
                      foregroundColor: AppColors.textDark,
                    ),
                  ),
                ],
                if (isRated) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Your Rating',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < order.rating! ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 24,
                      );
                    }),
                  ),
                  if (order.reviewText != null && order.reviewText!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '"${order.reviewText}"',
                      style: const TextStyle(
                        fontStyle: FontStyle.italic,
                        color: AppColors.textGrey,
                        fontSize: 14,
                      ),
                    ),
                  ],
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

  void _showRatingDialog(BuildContext context, CustomerOrder order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: _RatingDialog(order: order),
        );
      },
    );
  }
}

class _RatingDialog extends StatefulWidget {
  const _RatingDialog({required this.order});
  final CustomerOrder order;

  @override
  State<_RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<_RatingDialog> {
  int _selectedRating = 0;
  final TextEditingController _reviewController = TextEditingController();
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Rate your order',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return IconButton(
                icon: Icon(
                  index < _selectedRating ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                  size: 40,
                ),
                onPressed: () {
                  setState(() {
                    _selectedRating = index + 1;
                  });
                },
              );
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reviewController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Tell us about your experience (optional)',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.inputBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isSubmitting || _selectedRating == 0
                  ? null
                  : () async {
                      setState(() {
                        _isSubmitting = true;
                      });

                      final controller = context.read<CustomerOrdersController>();
                      final success = await controller.submitRating(
                        order: widget.order,
                        rating: _selectedRating,
                        reviewText: _reviewController.text.trim(),
                      );

                      if (!mounted) return;

                      setState(() {
                        _isSubmitting = false;
                      });

                      if (success) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Thank you for your feedback!')),
                        );
                        // Refresh the screen
                        Navigator.pushReplacement(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation1, animation2) =>
                                CustomerOrderDetailScreen(
                              order: controller.orders.firstWhere(
                                  (o) => o.orderId == widget.order.orderId),
                            ),
                            transitionDuration: Duration.zero,
                            reverseTransitionDuration: Duration.zero,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(controller.errorMessage ?? 'Failed to submit rating')),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Submit Rating', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
