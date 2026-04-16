import '../models/customer_profile.dart';

abstract class CustomerProfileService {
  Future<CustomerProfileData> fetchProfile();
}
