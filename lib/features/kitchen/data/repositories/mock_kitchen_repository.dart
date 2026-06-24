import 'package:injectable/injectable.dart' hide Order;
import 'package:central_kitchen_fe/core/network/mock_database.dart';
import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';
import 'package:central_kitchen_fe/features/kitchen/domain/repositories/kitchen_repository.dart';
import 'package:central_kitchen_fe/models/order.dart';

@Environment(Environment.dev)
@LazySingleton(as: KitchenRepository)
class MockKitchenRepository implements KitchenRepository {
  final MockDatabase _mockDatabase;

  MockKitchenRepository(this._mockDatabase);

  @override
  Future<List<Order>> getIncomingOrders() async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockDatabase.getOrders();
  }

  @override
  Future<Order> updateOrderStatus(String orderId, OrderStatus status) async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 400));
    _mockDatabase.updateOrderStatus(orderId, status);
    return _mockDatabase.getOrders().firstWhere((o) => o.id == orderId);
  }

  @override
  Future<Order> cancelOrder(String orderId, String reason) async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 400));
    _mockDatabase.updateOrderStatus(orderId, OrderStatus.cancelled);
    // In mock mode, we just mark it cancelled
    return _mockDatabase.getOrders().firstWhere((o) => o.id == orderId);
  }
}
