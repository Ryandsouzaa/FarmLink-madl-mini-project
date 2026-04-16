enum DeliveryOption { selfPickup, deliveryService, thirdPartyLogistics }

extension DeliveryOptionX on DeliveryOption {
  String get label {
    switch (this) {
      case DeliveryOption.selfPickup:
        return 'Self Pickup';
      case DeliveryOption.deliveryService:
        return 'Delivery Service';
      case DeliveryOption.thirdPartyLogistics:
        return 'Third Party Logistics';
    }
  }
}

enum DeliveryEventState { done, active, pending }

class DeliveryTrackingEvent {
  const DeliveryTrackingEvent({
    required this.title,
    required this.subtitle,
    required this.state,
  });

  final String title;
  final String subtitle;
  final DeliveryEventState state;
}

class CustomerDeliveryTracking {
  const CustomerDeliveryTracking({
    required this.orderCode,
    required this.statusLabel,
    required this.estimatedDeliveryLabel,
    required this.selectedOption,
    required this.timeline,
    this.destinationAddress,
    this.trackingLat,
    this.trackingLng,
    this.destinationLat,
    this.destinationLng,
    this.lastUpdatedEpochMs,
  });

  final String orderCode;
  final String statusLabel;
  final String estimatedDeliveryLabel;
  final DeliveryOption selectedOption;
  final List<DeliveryTrackingEvent> timeline;
  final String? destinationAddress;
  final double? trackingLat;
  final double? trackingLng;
  final double? destinationLat;
  final double? destinationLng;
  final int? lastUpdatedEpochMs;

  bool get hasTrackingCoordinates {
    return trackingLat != null && trackingLng != null;
  }

  CustomerDeliveryTracking copyWith({
    String? orderCode,
    String? statusLabel,
    String? estimatedDeliveryLabel,
    DeliveryOption? selectedOption,
    List<DeliveryTrackingEvent>? timeline,
    String? destinationAddress,
    double? trackingLat,
    double? trackingLng,
    double? destinationLat,
    double? destinationLng,
    int? lastUpdatedEpochMs,
  }) {
    return CustomerDeliveryTracking(
      orderCode: orderCode ?? this.orderCode,
      statusLabel: statusLabel ?? this.statusLabel,
      estimatedDeliveryLabel:
          estimatedDeliveryLabel ?? this.estimatedDeliveryLabel,
      selectedOption: selectedOption ?? this.selectedOption,
      timeline: timeline ?? this.timeline,
      destinationAddress: destinationAddress ?? this.destinationAddress,
      trackingLat: trackingLat ?? this.trackingLat,
      trackingLng: trackingLng ?? this.trackingLng,
      destinationLat: destinationLat ?? this.destinationLat,
      destinationLng: destinationLng ?? this.destinationLng,
      lastUpdatedEpochMs: lastUpdatedEpochMs ?? this.lastUpdatedEpochMs,
    );
  }
}
