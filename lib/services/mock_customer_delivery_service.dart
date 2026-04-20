import 'dart:async';

import '../models/customer_delivery.dart';
import 'customer_delivery_service.dart';

class MockCustomerDeliveryService implements CustomerDeliveryService {
  MockCustomerDeliveryService() {
    _controller.add(_tracking);
  }

  final StreamController<CustomerDeliveryTracking> _controller =
      StreamController<CustomerDeliveryTracking>.broadcast();

  CustomerDeliveryTracking _tracking = const CustomerDeliveryTracking(
    orderCode: '#2458',
    statusLabel: 'In Transit',
    estimatedDeliveryLabel: 'Today, 2:30 PM',
    selectedOption: DeliveryOption.deliveryService,
    timeline: <DeliveryTrackingEvent>[
      DeliveryTrackingEvent(
        title: 'Order Picked Up',
        subtitle: 'Today, 10:30 AM',
        state: DeliveryEventState.done,
      ),
      DeliveryTrackingEvent(
        title: 'In Transit',
        subtitle: '',
        state: DeliveryEventState.active,
      ),
      DeliveryTrackingEvent(
        title: 'Out for Delivery',
        subtitle: 'Estimated: 2:30 PM',
        state: DeliveryEventState.pending,
      ),
    ],
    destinationAddress: 'Temple Road, Kandy',
    trackingLat: 7.2906,
    trackingLng: 80.6337,
    destinationLat: 7.2965,
    destinationLng: 80.6352,
    lastUpdatedEpochMs: 0,
  );

  @override
  Future<CustomerDeliveryTracking> fetchTracking() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return _tracking;
  }

  @override
  Stream<CustomerDeliveryTracking> watchTracking() {
    return _controller.stream;
  }

  @override
  Stream<List<CustomerDeliveryTracking>> watchAllTrackings() {
    return _controller.stream.map((t) => [t]);
  }

  @override
  Future<CustomerDeliveryTracking> setDeliveryOption(
    DeliveryOption option,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));

    _tracking = _tracking.copyWith(selectedOption: option);
    _controller.add(_tracking);
    return _tracking;
  }
}
