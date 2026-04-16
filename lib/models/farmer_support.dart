enum FarmerHelpOptionType { faqsGuides, chatSupport, reportIssue }

enum FarmerQuickActionType { contactSupport, emailSupport }

class FarmerHelpOption {
  const FarmerHelpOption({
    required this.type,
    required this.title,
    required this.description,
    required this.actionLabel,
  });

  final FarmerHelpOptionType type;
  final String title;
  final String description;
  final String actionLabel;
}

class FarmerQuickAction {
  const FarmerQuickAction({
    required this.type,
    required this.label,
  });

  final FarmerQuickActionType type;
  final String label;
}

class FarmerSupportData {
  const FarmerSupportData({
    required this.heading,
    required this.subheading,
    required this.options,
    required this.quickActions,
  });

  final String heading;
  final String subheading;
  final List<FarmerHelpOption> options;
  final List<FarmerQuickAction> quickActions;
}
