import '../models/farmer_order.dart';

abstract class FarmerOrdersService {
  Future<List<FarmerOrder>> fetchOrders();

  Future<List<FarmerConversation>> fetchConversations();

  Future<FarmerOrder> updateOrderStatus({
    required String orderCode,
    required FarmerOrderStatus status,
  });
}
