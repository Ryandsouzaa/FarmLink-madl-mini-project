enum CustomerCatalogCategory { allItems, vegetables, fruits, grains }

extension CustomerCatalogCategoryX on CustomerCatalogCategory {
  String get label {
    switch (this) {
      case CustomerCatalogCategory.allItems:
        return 'All Items';
      case CustomerCatalogCategory.vegetables:
        return 'Vegetables';
      case CustomerCatalogCategory.fruits:
        return 'Fruits';
      case CustomerCatalogCategory.grains:
        return 'Grains';
    }
  }
}

class CustomerProduct {
  const CustomerProduct({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.pricePerUnit,
    required this.unitLabel,
    required this.imageUrl,
    required this.category,
    this.badge,
  });

  final String id;
  final String name;
  final String subtitle;
  final double pricePerUnit;
  final String unitLabel;
  final String imageUrl;
  final CustomerCatalogCategory category;
  final String? badge;
}
