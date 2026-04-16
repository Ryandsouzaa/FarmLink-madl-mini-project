import '../models/customer_delivery.dart';

abstract class CustomerDeliveryService {
  Future<CustomerDeliveryTracking> fetchTracking();

  Stream<CustomerDeliveryTracking> watchTracking();

  Future<CustomerDeliveryTracking> setDeliveryOption(DeliveryOption option);
}
