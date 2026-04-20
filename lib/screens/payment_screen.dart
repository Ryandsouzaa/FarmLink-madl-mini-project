import 'package:flutter/material.dart';

import '../models/customer_checkout.dart';
import '../services/customer_payment_service_factory.dart';
import '../state/customer_payment_controller.dart';
import '../theme/app_theme.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, this.checkoutData});

  static const String routeName = '/payment';

  final CustomerCheckoutData? checkoutData;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final TextEditingController _mobileController = TextEditingController();
  late final CustomerPaymentController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CustomerPaymentController(
      paymentService: buildCustomerPaymentService(),
    );
    _controller.loadCheckout(widget.checkoutData ?? _emptyCheckoutData());
  }

  @override
  void dispose() {
    _mobileController.dispose();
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
              final CustomerCheckoutData? checkout = _controller.checkoutData;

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
                        const Expanded(
                          child: Text(
                            'Complete Payment',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(right: 10),
                          child: Icon(
                            Icons.lock,
                            size: 16,
                            color: AppColors.primary,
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
                          if (_controller.isLoading && checkout == null)
                            const _PaymentStatusCard(
                              title: 'Loading checkout...',
                              message:
                                  'Please wait while we fetch checkout details.',
                              showLoader: true,
                            )
                          else if (_controller.errorMessage != null &&
                              checkout == null)
                            _PaymentStatusCard(
                              title: 'Unable to load checkout',
                              message: _controller.errorMessage!,
                              actionLabel: 'Retry',
                              onAction: () => _controller.loadCheckout(
                                widget.checkoutData ?? _emptyCheckoutData(),
                              ),
                            )
                          else if (checkout != null) ...<Widget>[
                            _CardSection(
                              title: 'Order Summary',
                              child: Column(
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: AppColors.primary.withValues(
                                            alpha: 0.12,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.person,
                                          size: 20,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              checkout.customerName
                                                      .trim()
                                                      .isEmpty
                                                  ? 'Customer'
                                                  : checkout.customerName,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textDark,
                                              ),
                                            ),
                                            Text(
                                              checkout.customerLocation
                                                      .trim()
                                                      .isEmpty
                                                  ? 'Location unavailable'
                                                  : checkout.customerLocation,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColors.textGrey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Divider(
                                    height: 20,
                                    color: AppColors.inputBorder,
                                  ),
                                  ...checkout.lines.map(
                                    (CustomerCheckoutLine line) => Padding(
                                      padding: const EdgeInsets.only(bottom: 8),
                                      child: _OrderLine(
                                        itemName: line.itemName,
                                        itemQtyPrice:
                                            '${line.quantity} ${line.unitLabel} x ${_currency(line.unitPrice)}',
                                        amount: _currency(line.amount),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            _CardSection(
                              title: 'Payment Method',
                              child: Column(
                                children: <Widget>[
                                  _PaymentOptionTile(
                                    title: 'Mobile Wallet',
                                    icon: Icons.account_balance_wallet,
                                    selected:
                                        _controller.selectedMethod ==
                                        PaymentMethodType.mobileWallet,
                                    onTap: () {
                                      _controller.selectMethod(
                                        PaymentMethodType.mobileWallet,
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  _PaymentOptionTile(
                                    title: 'Bank Transfer',
                                    icon: Icons.account_balance,
                                    selected:
                                        _controller.selectedMethod ==
                                        PaymentMethodType.bankTransfer,
                                    onTap: () {
                                      _controller.selectMethod(
                                        PaymentMethodType.bankTransfer,
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 8),
                                  _PaymentOptionTile(
                                    title: 'Cash on Delivery',
                                    icon: Icons.payments,
                                    selected:
                                        _controller.selectedMethod ==
                                        PaymentMethodType.cashOnDelivery,
                                    onTap: () {
                                      _controller.selectMethod(
                                        PaymentMethodType.cashOnDelivery,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            _CardSection(
                              title: 'Payment Details',
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    _requiresMobile()
                                        ? 'Mobile Number'
                                        : 'Mobile Number (optional)',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textGrey,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _mobileController,
                                    keyboardType: TextInputType.phone,
                                    decoration: InputDecoration(
                                      hintText: 'Enter mobile number',
                                      hintStyle: const TextStyle(
                                        color: AppColors.cardBorder,
                                        fontSize: 14,
                                      ),
                                      filled: true,
                                      fillColor: const Color(0xFFFAFAFA),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 12,
                                          ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                          color: AppColors.inputBorder,
                                        ),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                          color: AppColors.inputBorder,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        borderSide: const BorderSide(
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _SummaryLine(
                                    label: 'Subtotal',
                                    value: _currency(checkout.subtotal),
                                  ),
                                  const SizedBox(height: 6),
                                  _SummaryLine(
                                    label: 'Delivery Fee',
                                    value: _currency(checkout.deliveryFee),
                                  ),
                                  const SizedBox(height: 6),
                                  _SummaryLine(
                                    label: 'Total',
                                    value: _currency(checkout.total),
                                    bold: true,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            InkWell(
                              onTap: () => _controller.setAcceptedTerms(
                                !_controller.acceptedTerms,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Container(
                                    width: 14,
                                    height: 14,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3),
                                      border: Border.all(
                                        color: AppColors.cardBorder,
                                      ),
                                      color: _controller.acceptedTerms
                                          ? AppColors.primary.withValues(
                                              alpha: 0.2,
                                            )
                                          : Colors.transparent,
                                    ),
                                    child: _controller.acceptedTerms
                                        ? const Icon(
                                            Icons.check,
                                            size: 11,
                                            color: AppColors.primary,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'I agree to the Terms and Conditions and confirm this order',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textGrey,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                          ] else
                            const _PaymentStatusCard(
                              title: 'Checkout unavailable',
                              message:
                                  'Unable to prepare payment at this time.',
                            ),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      border: Border(
                        top: BorderSide(color: AppColors.inputBorder),
                      ),
                    ),
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _canSubmit(checkout)
                            ? () => _submitPayment(checkout!)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                        icon: _controller.isSubmitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.white,
                                  ),
                                ),
                              )
                            : const Icon(Icons.lock, size: 16),
                        label: Text(
                          checkout == null
                              ? 'Pay'
                              : 'Pay ${_currency(checkout.total)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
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

  bool _requiresMobile() {
    return _controller.selectedMethod != PaymentMethodType.cashOnDelivery;
  }

  bool _canSubmit(CustomerCheckoutData? checkout) {
    if (checkout == null) {
      return false;
    }
    if (_controller.isSubmitting || !_controller.acceptedTerms) {
      return false;
    }
    if (_requiresMobile() && _mobileController.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  Future<void> _submitPayment(CustomerCheckoutData checkout) async {
    // Simulate payment screen before actual backend submission
    final bool? simulatedSuccess = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return _PaymentSimulationDialog(
          method: _controller.selectedMethod,
          amount: checkout.total,
        );
      },
    );

    if (simulatedSuccess != true || !mounted) {
      return;
    }

    final bool success = await _controller.submitPayment(
      mobileNumber: _mobileController.text.trim(),
    );

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment initiated successfully')),
      );
      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil('/home', (Route<dynamic> route) => false);
      return;
    }

    _showError('Payment failed. Please try again.');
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

  CustomerCheckoutData _emptyCheckoutData() {
    return const CustomerCheckoutData(
      customerName: '',
      customerLocation: '',
      lines: <CustomerCheckoutLine>[],
      subtotal: 0,
      deliveryFee: 0,
      total: 0,
    );
  }
}

class _PaymentSimulationDialog extends StatefulWidget {
  const _PaymentSimulationDialog({required this.method, required this.amount});

  final PaymentMethodType method;
  final double amount;

  @override
  State<_PaymentSimulationDialog> createState() =>
      _PaymentSimulationDialogState();
}

class _PaymentSimulationDialogState extends State<_PaymentSimulationDialog> {
  bool _processing = false;
  final TextEditingController _pinController = TextEditingController();

  void _onConfirm() async {
    setState(() => _processing = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_processing) {
      return AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              widget.method == PaymentMethodType.cashOnDelivery
                  ? 'Verifying...'
                  : 'Processing Payment...',
            ),
          ],
        ),
      );
    }

    if (widget.method == PaymentMethodType.cashOnDelivery) {
      return AlertDialog(
        title: const Text('Confirm Order'),
        content: Text(
          'You will pay RS ${widget.amount.toStringAsFixed(2)} when the order arrives.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _onConfirm,
            child: const Text('Confirm COD'),
          ),
        ],
      );
    }

    // Require PIN for mobile wallet or bank transfer
    return AlertDialog(
      title: Text('Pay RS ${widget.amount.toStringAsFixed(2)}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Enter your 4-digit ${widget.method == PaymentMethodType.mobileWallet ? 'Wallet' : 'Bank'} PIN to authenticate this payment.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pinController,
            keyboardType: TextInputType.number,
            obscureText: true,
            maxLength: 4,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '****',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_pinController.text.length == 4) _onConfirm();
          },
          child: const Text('Pay Now'),
        ),
      ],
    );
  }
}

class _PaymentStatusCard extends StatelessWidget {
  const _PaymentStatusCard({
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

class _CardSection extends StatelessWidget {
  const _CardSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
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
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _OrderLine extends StatelessWidget {
  const _OrderLine({
    required this.itemName,
    required this.itemQtyPrice,
    required this.amount,
  });

  final String itemName;
  final String itemQtyPrice;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                itemName,
                style: const TextStyle(
                  color: AppColors.textDark,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                itemQtyPrice,
                style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
              ),
            ],
          ),
        ),
        Text(
          amount,
          style: const TextStyle(
            color: AppColors.textDark,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PaymentOptionTile extends StatelessWidget {
  const _PaymentOptionTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.cardBorder),
                color: selected ? AppColors.primary : Colors.transparent,
              ),
            ),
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
            Icon(icon, size: 16, color: const Color(0xFF6366F1)),
          ],
        ),
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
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
            fontSize: bold ? 15 : 13,
            color: AppColors.textGrey,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 13,
            color: AppColors.textDark,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
