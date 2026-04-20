import '../models/farmer_profile.dart';
import 'farmer_profile_service.dart';

class MockFarmerProfileService implements FarmerProfileService {
  MockFarmerProfileService({
    required this.userName,
    required this.farmName,
    required this.location,
  });

  final String userName;
  final String farmName;
  final String location;

  @override
  Future<FarmerProfileData> fetchProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));

    return FarmerProfileData(
      fullName: userName,
      farmName: farmName,
      location: location,
      avatarUrl: '',
      description: '',
      badges: const <String>[
        'Top Seller',
        '100% Organic Verified',
        '100 Orders Fulfilled',
      ],
    );
  }
}
