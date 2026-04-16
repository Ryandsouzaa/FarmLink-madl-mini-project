import '../models/customer_profile.dart';
import 'customer_profile_service.dart';

class MockCustomerProfileService implements CustomerProfileService {
  @override
  Future<CustomerProfileData> fetchProfile() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));

    return const CustomerProfileData(
      fullName: '',
      badgeText: '',
      phone: '',
      email: '',
      location: '',
      avatarUrl: '',
      recentOrders: <CustomerProfileOrder>[],
      favoriteShops: <CustomerFavoriteShop>[],
      reviews: <CustomerReview>[],
    );
  }
}
