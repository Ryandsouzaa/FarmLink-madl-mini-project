class FirestoreSchema {
  const FirestoreSchema._();

  static const String users = 'users';
  static const String products = 'products';
  static const String carts = 'carts';
  static const String customerOrders = 'customerOrders';
  static const String customerDelivery = 'customerDelivery';
  static const String customerPayments = 'customerPayments';
  static const String customerProfiles = 'customerProfiles';

  static const String farmerListings = 'farmerListings';
  static const String farmerOrders = 'farmerOrders';
  static const String farmerConversations = 'farmerConversations';
  static const String chatHistory = 'chatHistory';
  static const String farmerWallet = 'farmerWallet';
  static const String farmerProfiles = 'farmerProfiles';
  static const String farmerSupport = 'farmerSupport';
  static const String farmerSupportActions = 'farmerSupportActions';
  static const String farmerSupportTickets = 'farmerSupportTickets';
}

class FirestoreSubcollections {
  const FirestoreSubcollections._();

  static const String items = 'items';
  static const String orders = 'orders';
  static const String transactions = 'transactions';
}

class FirestoreFields {
  const FirestoreFields._();

  static const String uid = 'uid';
  static const String ownerUid = 'ownerUid';
  static const String role = 'role';
  static const String createdAt = 'createdAt';
  static const String updatedAt = 'updatedAt';

  static const String status = 'status';
  static const String orderCode = 'orderCode';
  static const String orderId = 'orderId';

  static const String deliveryMethod = 'deliveryMethod';
  static const String selectedOption = 'selectedOption';
  static const String timeline = 'timeline';
  static const String trackingLat = 'trackingLat';
  static const String trackingLng = 'trackingLng';
  static const String destinationLat = 'destinationLat';
  static const String destinationLng = 'destinationLng';
}
