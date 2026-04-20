enum CustomerProfileOrderStatus { shipping, delivered, pending, cancelled }

class CustomerProfileOrder {
  const CustomerProfileOrder({
    required this.id,
    required this.date,
    required this.title,
    required this.quantity,
    required this.status,
    required this.amount,
  });

  final String id;
  final String date;
  final String title;
  final String quantity;
  final CustomerProfileOrderStatus status;
  final double amount;
}

class CustomerFavoriteShop {
  const CustomerFavoriteShop({required this.name, required this.category});

  final String name;
  final String category;
}

class CustomerReview {
  const CustomerReview({
    required this.shop,
    required this.review,
    required this.date,
    required this.rating,
  });

  final String shop;
  final String review;
  final String date;
  final double rating;
}

class CustomerProfileData {
  const CustomerProfileData({
    required this.fullName,
    required this.badgeText,
    required this.badges,
    required this.phone,
    required this.email,
    required this.location,
    required this.avatarUrl,
    required this.recentOrders,
    required this.favoriteShops,
    required this.reviews,
  });

  final String fullName;
  final String badgeText;
  final List<String> badges;
  final String phone;
  final String email;
  final String location;
  final String avatarUrl;
  final List<CustomerProfileOrder> recentOrders;
  final List<CustomerFavoriteShop> favoriteShops;
  final List<CustomerReview> reviews;
}
