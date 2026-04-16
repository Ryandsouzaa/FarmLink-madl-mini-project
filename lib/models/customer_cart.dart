enum DeliveryMethod { homeDelivery, pickupFromFarm }

class CustomerCartItem {
  const CustomerCartItem({
    required this.id,
    required this.name,
    required this.seller,
    required this.location,
    required this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    required this.unitLabel,
  });

  final String id;
  final String name;
  final String seller;
  final String location;
  final String imageUrl;
  final double unitPrice;
  final int quantity;
  final String unitLabel;

  CustomerCartItem copyWith({
    String? id,
    String? name,
    String? seller,
    String? location,
    String? imageUrl,
    double? unitPrice,
    int? quantity,
    String? unitLabel,
  }) {
    return CustomerCartItem(
      id: id ?? this.id,
      name: name ?? this.name,
      seller: seller ?? this.seller,
      location: location ?? this.location,
      imageUrl: imageUrl ?? this.imageUrl,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      unitLabel: unitLabel ?? this.unitLabel,
    );
  }
}
