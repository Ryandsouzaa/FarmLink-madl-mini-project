import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/invoice_generator.dart';
import 'farmer_support_screen.dart';

class FarmerOrderDetailScreen extends StatelessWidget {
  const FarmerOrderDetailScreen({super.key, required this.detail});

  final FarmerOrderDetailData detail;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
        ),
        titleSpacing: 0,
        title: Text(
          'Order ${detail.orderCode}',
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () {
              InvoiceGenerator.generateAndPrintInvoice(detail);
            },
            icon: const Icon(Icons.download, color: Color(0xFF2563EB)),
          ),
        ],
      ),
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(0, 6, 0, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0xFF0EA5E9), width: 2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: const <Widget>[
                          Icon(Icons.circle, size: 8, color: AppColors.primary),
                          SizedBox(width: 6),
                          Text(
                            'Delivered',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Delivered on ${detail.deliveredOn}',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: AppColors.inputBorder),
                _Section(
                  title: 'Delivery Address',
                  child: Text(
                    detail.deliveryAddress,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textDark,
                      height: 1.25,
                    ),
                  ),
                ),
                _Section(
                  title: 'Order Items',
                  child: Column(
                    children: detail.items.map((final FarmerOrderItem item) {
                      return Column(
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: SizedBox(
                                  width: 48,
                                  height: 48,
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
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    Text(
                                      'Qty: ${item.quantityText}',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                item.amountText,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ],
                          ),
                          const Divider(
                            height: 18,
                            color: AppColors.inputBorder,
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
                _Section(
                  title: 'Payment Details',
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.credit_card,
                        size: 16,
                        color: AppColors.textGrey,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              detail.paymentMethod,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark,
                              ),
                            ),
                            Text(
                              detail.paymentRef,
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                  child: Column(
                    children: <Widget>[
                      _AmountLine(
                        label: 'Subtotal',
                        value: detail.subtotalText,
                      ),
                      const SizedBox(height: 6),
                      _AmountLine(
                        label: 'Delivery Fee',
                        value: detail.deliveryFeeText,
                      ),
                      const SizedBox(height: 6),
                      _AmountLine(
                        label: 'Discount',
                        value: detail.discountText,
                        valueColor: AppColors.primary,
                      ),
                      const Divider(height: 18, color: AppColors.inputBorder),
                      _AmountLine(
                        label: 'Total',
                        value: detail.totalText,
                        bold: true,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
                  child: SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () {
                        InvoiceGenerator.generateAndPrintInvoice(detail);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Download Invoice'),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                  child: SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          FarmerSupportScreen.routeName,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textGrey,
                        side: const BorderSide(color: AppColors.inputBorder),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Need Help?'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

class _AmountLine extends StatelessWidget {
  const _AmountLine({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: AppColors.textGrey,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 18 : 14,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            color: valueColor ?? AppColors.textDark,
          ),
        ),
      ],
    );
  }
}

class FarmerOrderDetailData {
  const FarmerOrderDetailData({
    required this.orderCode,
    required this.deliveredOn,
    required this.deliveryAddress,
    required this.items,
    required this.paymentMethod,
    required this.paymentRef,
    required this.subtotalText,
    required this.deliveryFeeText,
    required this.discountText,
    required this.totalText,
  });

  final String orderCode;
  final String deliveredOn;
  final String deliveryAddress;
  final List<FarmerOrderItem> items;
  final String paymentMethod;
  final String paymentRef;
  final String subtotalText;
  final String deliveryFeeText;
  final String discountText;
  final String totalText;
}

class FarmerOrderItem {
  const FarmerOrderItem({
    required this.name,
    required this.quantityText,
    required this.amountText,
    required this.imageUrl,
  });

  final String name;
  final String quantityText;
  final String amountText;
  final String imageUrl;
}
