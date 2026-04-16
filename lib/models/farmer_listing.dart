enum FarmerListingCategory { fruits, vegetables, grains, other }

extension FarmerListingCategoryX on FarmerListingCategory {
  String get label {
    switch (this) {
      case FarmerListingCategory.fruits:
        return 'Fruits';
      case FarmerListingCategory.vegetables:
        return 'Vegetables';
      case FarmerListingCategory.grains:
        return 'Grains';
      case FarmerListingCategory.other:
        return 'Other';
    }
  }
}

FarmerListingCategory inferCategoryFromName(String cropName) {
  final String value = cropName.toLowerCase();
  if (value.contains('mango') ||
      value.contains('banana') ||
      value.contains('apple') ||
      value.contains('papaya') ||
      value.contains('orange')) {
    return FarmerListingCategory.fruits;
  }

  if (value.contains('rice') ||
      value.contains('grain') ||
      value.contains('wheat') ||
      value.contains('corn')) {
    return FarmerListingCategory.grains;
  }

  if (value.contains('carrot') ||
      value.contains('onion') ||
      value.contains('tomato') ||
      value.contains('chili') ||
      value.contains('spinach')) {
    return FarmerListingCategory.vegetables;
  }

  return FarmerListingCategory.other;
}

String defaultImageForCategory(FarmerListingCategory category) {
  switch (category) {
    case FarmerListingCategory.fruits:
      return '';
    case FarmerListingCategory.grains:
      return '';
    case FarmerListingCategory.vegetables:
      return '';
    case FarmerListingCategory.other:
      return '';
  }
}

class FarmerListing {
  const FarmerListing({
    required this.id,
    required this.cropName,
    required this.category,
    required this.description,
    required this.location,
    required this.quantityKg,
    required this.pricePerKg,
    required this.imageUrl,
    required this.isAvailable,
  });

  final String id;
  final String cropName;
  final FarmerListingCategory category;
  final String description;
  final String location;
  final int quantityKg;
  final double pricePerKg;
  final String imageUrl;
  final bool isAvailable;

  FarmerListing copyWith({
    String? id,
    String? cropName,
    FarmerListingCategory? category,
    String? description,
    String? location,
    int? quantityKg,
    double? pricePerKg,
    String? imageUrl,
    bool? isAvailable,
  }) {
    return FarmerListing(
      id: id ?? this.id,
      cropName: cropName ?? this.cropName,
      category: category ?? this.category,
      description: description ?? this.description,
      location: location ?? this.location,
      quantityKg: quantityKg ?? this.quantityKg,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
