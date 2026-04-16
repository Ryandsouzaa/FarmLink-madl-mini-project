import '../models/farmer_support.dart';
import 'farmer_support_service.dart';

class MockFarmerSupportService implements FarmerSupportService {
  @override
  Future<FarmerSupportData> fetchSupportData() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));

    return const FarmerSupportData(
      heading: 'How can we help you?',
      subheading: 'Choose from the options below to get support',
      options: <FarmerHelpOption>[
        FarmerHelpOption(
          type: FarmerHelpOptionType.faqsGuides,
          title: 'FAQs & Guides',
          description: 'Browse tutorials on app usage and pricing strategies',
          actionLabel: 'View guides',
        ),
        FarmerHelpOption(
          type: FarmerHelpOptionType.chatSupport,
          title: 'Chat Support',
          description: 'Connect with our support team in real-time',
          actionLabel: 'Start chat',
        ),
        FarmerHelpOption(
          type: FarmerHelpOptionType.reportIssue,
          title: 'Report Issues',
          description: 'Report fraud, payment disputes, or technical issues',
          actionLabel: 'Report issue',
        ),
      ],
      quickActions: <FarmerQuickAction>[
        FarmerQuickAction(
          type: FarmerQuickActionType.contactSupport,
          label: 'Contact Support',
        ),
        FarmerQuickAction(
          type: FarmerQuickActionType.emailSupport,
          label: 'Email Us',
        ),
      ],
    );
  }

  @override
  Future<String> triggerHelpOption(FarmerHelpOptionType type) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));

    switch (type) {
      case FarmerHelpOptionType.faqsGuides:
        return 'Guides view will be added in the next iteration';
      case FarmerHelpOptionType.chatSupport:
        return 'Live chat is starting soon';
      case FarmerHelpOptionType.reportIssue:
        return 'Issue report flow will open shortly';
    }
  }

  @override
  Future<String> triggerQuickAction(FarmerQuickActionType type) async {
    await Future<void>.delayed(const Duration(milliseconds: 160));

    switch (type) {
      case FarmerQuickActionType.contactSupport:
        return 'Support call option coming soon';
      case FarmerQuickActionType.emailSupport:
        return 'Support email option coming soon';
    }
  }
}
