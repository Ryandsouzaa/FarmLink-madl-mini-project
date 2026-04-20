import '../models/customer_profile.dart';
import 'customer_profile_service.dart';

class MockCustomerProfileService implements CustomerProfileService {
  CustomerProfileData _mockData = const CustomerProfileData(
    fullName: 'Rachael Chakraborty',
    badgeText: 'Eco-Warrior',
    badges: <String>['Eco-Warrior', 'Local Supporter'],
    phone: '+1 234 567 8900',
    email: 'rachael@example.com',
    location: 'Mumbai',
    avatarUrl: 'https://i.pravatar.cc/150',
    recentOrders: <CustomerProfileOrder>[],
    favoriteShops: <CustomerFavoriteShop>[],
    reviews: <CustomerReview>[],
  );

  @override
  Future<CustomerProfileData> fetchProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return _mockData;
  }

  @override
  Future<void> updateProfile(CustomerProfileData profile) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    _mockData = profile;
  }
}
