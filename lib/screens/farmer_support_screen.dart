import 'package:flutter/material.dart';

import '../models/farmer_support.dart';
import '../services/farmer_support_service_factory.dart';
import '../state/farmer_support_controller.dart';
import '../theme/app_theme.dart';


class FarmerSupportScreen extends StatefulWidget {
  const FarmerSupportScreen({super.key});

  static const String routeName = '/farmer-support';

  @override
  State<FarmerSupportScreen> createState() => _FarmerSupportScreenState();
}

class _FarmerSupportScreenState extends State<FarmerSupportScreen> {
  late final FarmerSupportController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FarmerSupportController(
      supportService: buildFarmerSupportService(),
    );
    _controller.loadSupportData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        titleSpacing: 0,
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
        ),
        title: const Text(
          'Help Center',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Search will be added soon')),
              );
            },
            icon: const Icon(Icons.search, color: AppColors.textDark),
          ),
        ],
      ),
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          top: false,
          child: DefaultTabController(
            length: 2,
            child: Column(
              children: <Widget>[
                const SizedBox(
                  width: double.infinity,
                  child: TabBar(
                    indicatorColor: AppColors.primary,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: AppColors.textGrey,
                    dividerColor: AppColors.inputBorder,
                    tabs: <Widget>[
                      Tab(text: 'AI Assistant'),
                      Tab(text: 'My Tickets'),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    children: <Widget>[
                      // TAB 1: Real AI Gemini Chatbot
                      const Center(child: Text('AI Assistant currently unavailable')),
                      // TAB 2: Legacy Support Tickets
                      AnimatedBuilder(
                        animation: _controller,
                        builder: (BuildContext context, Widget? child) {
                          final FarmerSupportData? data =
                              _controller.supportData;

                          return SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                if (_controller.isLoading && data == null)
                                  const _SupportStatusCard(
                                    title: 'Loading help center...',
                                    message:
                                        'Please wait while we fetch support options.',
                                    showLoader: true,
                                  )
                                else if (_controller.errorMessage != null &&
                                    data == null)
                                  _SupportStatusCard(
                                    title: 'Unable to load support',
                                    message: _controller.errorMessage!,
                                    actionLabel: 'Retry',
                                    onAction: _controller.loadSupportData,
                                  )
                                else if (data != null) ...<Widget>[
                                  Text(
                                    data.heading,
                                    style: const TextStyle(
                                      fontSize: 34,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    data.subheading,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textGrey,
                                      height: 1.3,
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  ...data.options.map((
                                    FarmerHelpOption option,
                                  ) {
                                    final bool loading = _controller
                                        .isActionInFlight(
                                          'help:${option.type.name}',
                                        );

                                    return Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 10,
                                      ),
                                      child: _HelpOptionCard(
                                        icon: _optionIcon(option.type),
                                        iconBackground: _optionBackground(
                                          option.type,
                                        ),
                                        title: option.title,
                                        description: option.description,
                                        actionLabel: option.actionLabel,
                                        actionColor: _optionActionColor(
                                          option.type,
                                        ),
                                        loading: loading,
                                        onTap: () =>
                                            _runHelpOption(option.type),
                                      ),
                                    );
                                  }),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'MY TICKETS',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textGrey,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      color: AppColors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: AppColors.inputBorder),
                                    ),
                                    child: _localTickets.isEmpty ? const Center(
                                      child: Text(
                                        'No active tickets found.',
                                        style: TextStyle(color: AppColors.textGrey),
                                      ),
                                    ) : Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: _localTickets.map((t) => Padding(
                                        padding: const EdgeInsets.symmetric(vertical: 4),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.assignment, size: 16, color: AppColors.primary),
                                            const SizedBox(width: 8),
                                            Expanded(child: Text(t, style: const TextStyle(fontWeight: FontWeight.w500))),
                                          ],
                                        ),
                                      )).toList(),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'QUICK ACTIONS',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textGrey,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: data.quickActions
                                        .map((FarmerQuickAction action) {
                                          final bool loading = _controller
                                              .isActionInFlight(
                                                'quick:${action.type.name}',
                                              );

                                          return Expanded(
                                            child: Padding(
                                              padding: EdgeInsets.only(
                                                right:
                                                    action ==
                                                        data.quickActions.first
                                                    ? 8
                                                    : 0,
                                              ),
                                              child: _QuickActionButton(
                                                icon: _quickActionIcon(
                                                  action.type,
                                                ),
                                                label: action.label,
                                                loading: loading,
                                                onTap: () => _runQuickAction(
                                                  action.type,
                                                ),
                                              ),
                                            ),
                                          );
                                        })
                                        .toList(growable: false),
                                  ),
                                ] else
                                  const _SupportStatusCard(
                                    title: 'No support content',
                                    message:
                                        'Support options are currently unavailable.',
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  final List<String> _localTickets = [];

  Future<void> _runHelpOption(FarmerHelpOptionType type) async {
    if (type == FarmerHelpOptionType.reportIssue) {
      final String id = '#TCK-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
      setState(() {
        _localTickets.add('$id - App Issue Report (Pending)');
      });
      _showError('Ticket $id created. Support will review shortly.');
      return;
    }

    final String? message = await _controller.runHelpOption(type);

    if (!mounted) {
      return;
    }

    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    _showError('Unable to complete this action. Please try again.');
  }

  Future<void> _runQuickAction(FarmerQuickActionType type) async {
    final String? message = await _controller.runQuickAction(type);

    if (!mounted) {
      return;
    }

    if (message != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    _showError('Unable to complete this action. Please try again.');
  }

  void _showError(String fallbackMessage) {
    String message = _controller.errorMessage?.trim().isNotEmpty == true
        ? _controller.errorMessage!
        : fallbackMessage;
        
    // If not an actual error, we still want to clear it and show
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    _controller.clearError();
  }

  IconData _optionIcon(FarmerHelpOptionType type) {
    switch (type) {
      case FarmerHelpOptionType.faqsGuides:
        return Icons.menu_book_rounded;
      case FarmerHelpOptionType.chatSupport:
        return Icons.support_agent;
      case FarmerHelpOptionType.reportIssue:
        return Icons.warning_amber_rounded;
    }
  }

  Color _optionBackground(FarmerHelpOptionType type) {
    switch (type) {
      case FarmerHelpOptionType.faqsGuides:
        return const Color(0xFFDBEAFE);
      case FarmerHelpOptionType.chatSupport:
        return const Color(0xFFD1FAE5);
      case FarmerHelpOptionType.reportIssue:
        return const Color(0xFFFEE2E2);
    }
  }

  Color _optionActionColor(FarmerHelpOptionType type) {
    switch (type) {
      case FarmerHelpOptionType.faqsGuides:
        return const Color(0xFF2563EB);
      case FarmerHelpOptionType.chatSupport:
        return AppColors.primary;
      case FarmerHelpOptionType.reportIssue:
        return const Color(0xFFDC2626);
    }
  }

  IconData _quickActionIcon(FarmerQuickActionType type) {
    switch (type) {
      case FarmerQuickActionType.contactSupport:
        return Icons.call;
      case FarmerQuickActionType.emailSupport:
        return Icons.email;
    }
  }
}

class _SupportStatusCard extends StatelessWidget {
  const _SupportStatusCard({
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

class _HelpOptionCard extends StatelessWidget {
  const _HelpOptionCard({
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.actionColor,
    required this.onTap,
    this.loading = false,
  });

  final IconData icon;
  final Color iconBackground;
  final String title;
  final String description;
  final String actionLabel;
  final Color actionColor;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 16, color: AppColors.textDark),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.25,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    loading ? 'Please wait...' : '$actionLabel >',
                    style: TextStyle(
                      fontSize: 13,
                      color: actionColor,
                      fontWeight: FontWeight.w600,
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

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 14, color: AppColors.primary),
            const SizedBox(height: 4),
            Text(
              loading ? 'Loading...' : label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textDark,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
