import '../models/farmer_profile.dart';

abstract class FarmerProfileService {
  Future<FarmerProfileData> fetchProfile();
}
