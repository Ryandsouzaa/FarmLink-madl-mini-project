import '../models/farmer_support.dart';

abstract class FarmerSupportService {
  Future<FarmerSupportData> fetchSupportData();

  Future<String> triggerHelpOption(FarmerHelpOptionType type);

  Future<String> triggerQuickAction(FarmerQuickActionType type);
}
