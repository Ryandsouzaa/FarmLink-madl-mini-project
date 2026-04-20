import '../models/customer_delivery.dart';

abstract class CustomerDeliveryService {
  Future<CustomerDeliveryTracking> fetchTracking();

  Stream<CustomerDeliveryTracking> watchTracking();

  Stream<List<CustomerDeliveryTracking>> watchAllTrackings();

  Future<CustomerDeliveryTracking> setDeliveryOption(DeliveryOption option);
}
