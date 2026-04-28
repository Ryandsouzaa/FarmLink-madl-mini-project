import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/farmer_wallet.dart';
import '../services/farmer_wallet_service_factory.dart';
import '../state/farmer_wallet_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/farmer_side_widgets.dart';

class FarmerWalletTabScreen extends StatefulWidget {
  const FarmerWalletTabScreen({super.key, required this.userName});

  final String userName;

  @override
  State<FarmerWalletTabScreen> createState() => _FarmerWalletTabScreenState();
}

class _FarmerWalletTabScreenState extends State<FarmerWalletTabScreen> {
  late final FarmerWalletController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FarmerWalletController(
      walletService: buildFarmerWalletService(),
    );
    _controller.loadWallet();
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
        final FarmerWalletSummary? summary = _controller.summary;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FarmerAppHeader(userName: widget.userName),
                const SizedBox(height: 10),
                if (_controller.isLoading && summary == null)
                  const _WalletStatusCard(
                    title: 'Loading wallet...',
                    message: 'Please wait while we fetch your wallet summary.',
                    showLoader: true,
                  )
                else if (_controller.errorMessage != null && summary == null)
                  _WalletStatusCard(
                    title: 'Unable to load wallet',
                    message: _controller.errorMessage!,
                    actionLabel: 'Retry',
                    onAction: _controller.loadWallet,
                  )
                else
                  _buildWalletSummary(summary),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: <Widget>[
                    _WalletAction(
                      icon: Icons.account_balance,
                      iconBg: const Color(0xFFDBEAFE),
                      iconColor: const Color(0xFF2563EB),
                      label: 'Bank\nTransfer',
                      onTap: _requestWithdrawal,
                    ),
                    _WalletAction(
                      icon: Icons.account_balance_wallet,
                      iconBg: const Color(0xFFEDE9FE),
                      iconColor: const Color(0xFF7C3AED),
                      label: 'Mobile\nWallet',
                      onTap: _requestWithdrawal,
                    ),
                    _WalletAction(
                      icon: Icons.receipt_long,
                      iconBg: const Color(0xFFFFEDD5),
                      iconColor: const Color(0xFFEA580C),
                      label: 'Invoices',
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: (context) {
                            final invoices = _controller.transactions
                                .where((t) =>
                                    t.type == FarmerWalletTransactionType.paymentReceived ||
                                    t.type == FarmerWalletTransactionType.invoicePaid)
                                .toList();

                            return Container(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('All Past Invoices', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 16),
                                  if (invoices.isEmpty)
                                    const Padding(
                                      padding: EdgeInsets.symmetric(vertical: 20),
                                      child: Text('No invoices available yet.', style: TextStyle(color: AppColors.textGrey)),
                                    )
                                  else
                                    Flexible(
                                      child: ListView.builder(
                                        shrinkWrap: true,
                                        itemCount: invoices.length,
                                        itemBuilder: (context, index) {
                                          final t = invoices[index];
                                          return ListTile(
                                            contentPadding: EdgeInsets.zero,
                                            leading: Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFEDD5),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Icon(Icons.description, color: Color(0xFFEA580C)),
                                            ),
                                            title: Text(
                                              t.title.contains('INV') || t.title.contains('Order')
                                                  ? t.title
                                                  : 'INV-${t.id.hashCode.abs().toString().substring(0, 5)}',
                                              style: const TextStyle(fontWeight: FontWeight.w600),
                                            ),
                                            subtitle: Text('Generated: ${t.timeLabel}', style: const TextStyle(fontSize: 12)),
                                            trailing: Text(
                                              'RS ${t.amount.toStringAsFixed(0)}',
                                              style: const TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 14),
                                            ),
                                            onTap: () {
                                              Navigator.pop(context);
                                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Downloading Invoice...')));
                                            },
                                          );
                                        },
                                      ),
                                    ),
                                  const SizedBox(height: 20),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: () => Navigator.pop(context),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: AppColors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      ),
                                      child: const Text('Close'),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                        );
                      },
                    ),
                    _WalletAction(
                      icon: Icons.insights,
                      iconBg: const Color(0xFFD1FAE5),
                      iconColor: AppColors.primary,
                      label: 'Analytics',
                      onTap: () {
                        Navigator.pushNamed(context, '/farmer-analytics');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: <Widget>[
                    const Text(
                      'Recent Transactions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () {},
                      child: const Text(
                        'See All',
                        style: TextStyle(
                          fontSize: 13,
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildTransactions(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildWalletSummary(FarmerWalletSummary? summary) {
    final FarmerWalletSummary viewSummary =
        summary ??
        const FarmerWalletSummary(totalEarnings: 0, pendingAmount: 0);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: _SummaryBox(
                  title: 'Total Earnings',
                  value: _money(viewSummary.totalEarnings),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryBox(
                  title: 'Pending',
                  value: _money(viewSummary.pendingAmount),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: 140,
            height: 38,
            child: ElevatedButton.icon(
              onPressed: (_controller.isWithdrawing || _controller.isLoading)
                  ? null
                  : _requestWithdrawal,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              icon: const Icon(Icons.south, size: 14),
              label: Text(_controller.isWithdrawing ? 'Please...' : 'Withdraw'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactions() {
    if (_controller.isLoading && _controller.transactions.isEmpty) {
      return const _WalletStatusCard(
        title: 'Loading transactions...',
        message: 'Please wait while we fetch your transaction history.',
        showLoader: true,
      );
    }

    if (_controller.errorMessage != null && _controller.transactions.isEmpty) {
      return _WalletStatusCard(
        title: 'Unable to load transactions',
        message: _controller.errorMessage!,
        actionLabel: 'Retry',
        onAction: _controller.loadWallet,
      );
    }

    if (_controller.transactions.isEmpty) {
      return const _WalletStatusCard(
        title: 'No transactions yet',
        message: 'Your recent transactions will appear here.',
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        children: _controller.transactions
            .map((FarmerWalletTransaction item) {
              final _TxnStyle style = _txnStyle(item.type);

              return Column(
                children: <Widget>[
                  _TxnRow(
                    icon: style.icon,
                    iconBg: style.iconBg,
                    iconColor: style.iconColor,
                    title: item.title,
                    subtitle: item.subtitle,
                    amount: _amountText(item),
                    amountColor: style.amountColor,
                    time: item.timeLabel,
                  ),
                  if (item != _controller.transactions.last)
                    const Divider(color: AppColors.inputBorder),
                ],
              );
            })
            .toList(growable: false),
      ),
    );
  }

  Future<void> _requestWithdrawal() async {
    final TextEditingController amountController = TextEditingController();

    final dynamic result = await showDialog<dynamic>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Withdraw Funds'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Amount to Withdraw (RS)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(
                  Icons.phone_android,
                  color: AppColors.primary,
                ),
                title: const Text('Mobile Wallet (M-Pesa/M-Paisa)'),
                onTap: () => Navigator.pop(ctx, <String, dynamic>{'method': 'mobile', 'amount': amountController.text}),
              ),
              ListTile(
                leading: const Icon(
                  Icons.account_balance,
                  color: AppColors.primary,
                ),
                title: const Text('Direct Bank Transfer'),
                onTap: () => Navigator.pop(ctx, <String, dynamic>{'method': 'bank', 'amount': amountController.text}),
              ),
            ],
          ),
        );
      },
    );

    if (result == null || result is! Map<String, dynamic>) {
      return;
    }

    final double? amount = double.tryParse(result['amount'].toString());
    if (amount == null || amount <= 0) {
      _showErrorSnackBar('Please enter a valid amount.');
      return;
    }

    final String method = result['method'] as String;

    final bool success = await _controller.requestWithdrawal(amount);

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Withdrawal via $method initiated')),
      );
      return;
    }

    _showErrorSnackBar('Failed to request withdrawal. Please try again.');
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

  _TxnStyle _txnStyle(FarmerWalletTransactionType type) {
    switch (type) {
      case FarmerWalletTransactionType.paymentReceived:
        return const _TxnStyle(
          icon: Icons.south,
          iconBg: Color(0xFFD1FAE5),
          iconColor: AppColors.primary,
          amountColor: AppColors.primary,
        );
      case FarmerWalletTransactionType.withdrawal:
        return const _TxnStyle(
          icon: Icons.north,
          iconBg: Color(0xFFDBEAFE),
          iconColor: Color(0xFF2563EB),
          amountColor: AppColors.textDark,
        );
      case FarmerWalletTransactionType.invoicePaid:
        return const _TxnStyle(
          icon: Icons.receipt_long,
          iconBg: Color(0xFFFFEDD5),
          iconColor: Color(0xFFEA580C),
          amountColor: AppColors.primary,
        );
    }
  }

  String _money(double value) => 'RS ${value.toStringAsFixed(0)}';

  String _amountText(FarmerWalletTransaction transaction) {
    final bool isCredit =
        transaction.type != FarmerWalletTransactionType.withdrawal;
    final String sign = isCredit ? '+' : '-';
    return '$sign${_money(transaction.amount)}.00';
  }
}

class _WalletStatusCard extends StatelessWidget {
  const _WalletStatusCard({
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

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _WalletAction extends StatelessWidget {
  const _WalletAction({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          children: <Widget>[
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
              child: Icon(icon, size: 16, color: iconColor),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textDark,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TxnRow extends StatelessWidget {
  const _TxnRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
    required this.time,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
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
              Text(
                subtitle,
                style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Text(
              amount,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
            Text(
              time,
              style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
            ),
          ],
        ),
      ],
    );
  }
}

class _TxnStyle {
  const _TxnStyle({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.amountColor,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final Color amountColor;
}
