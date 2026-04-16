import '../models/farmer_order.dart';
import 'farmer_orders_service.dart';

class MockFarmerOrdersService implements FarmerOrdersService {
  final List<FarmerOrder> _orders = <FarmerOrder>[];

  static const List<FarmerConversation> _conversations = <FarmerConversation>[
    FarmerConversation(
      name: 'Kumara Perera',
      preview: 'I\'m interested in your rice harvest. What quantity...',
      time: '2:30 PM',
      unreadCount: 2,
    ),
    FarmerConversation(
      name: 'Malith Silva',
      preview: 'Thank you for the vegetables. They were fresh...',
      time: 'Yesterday',
    ),
    FarmerConversation(
      name: 'Amal Fernando',
      preview: 'Price agreed. I\'ll collect the produce tomorrow...',
      time: 'Mon',
    ),
  ];

  @override
  Future<List<FarmerOrder>> fetchOrders() async {
    await Future<void>.delayed(const Duration(milliseconds: 280));
    return List<FarmerOrder>.unmodifiable(_orders);
  }

  @override
  Future<List<FarmerConversation>> fetchConversations() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return List<FarmerConversation>.unmodifiable(_conversations);
  }

  @override
  Future<FarmerOrder> updateOrderStatus({
    required String orderCode,
    required FarmerOrderStatus status,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 260));

    final int index = _orders.indexWhere(
      (FarmerOrder item) => item.orderCode == orderCode,
    );
    if (index == -1) {
      throw StateError('Order not found');
    }

    final FarmerOrder updated = _orders[index].copyWith(status: status);
    _orders[index] = updated;
    return updated;
  }
}
