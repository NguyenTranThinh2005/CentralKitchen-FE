import 'package:injectable/injectable.dart' hide Order;
import 'package:central_kitchen_fe/core/network/mock_database.dart';
import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';
import 'package:central_kitchen_fe/features/store/domain/repositories/store_repository.dart';
import 'package:central_kitchen_fe/models/order.dart';
import 'package:central_kitchen_fe/models/product.dart';

@Environment(Environment.dev)
@LazySingleton(as: StoreRepository)
class MockStoreRepository implements StoreRepository {
  final MockDatabase _mockDatabase;

  MockStoreRepository(this._mockDatabase);

  @override
  Future<List<Product>> getMenuList() async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 400));
    return _mockDatabase.getProducts().where((p) => p.isAvailable).toList();
  }

  @override
  Future<List<Order>> getOrderList() async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 500));
    return _mockDatabase.getOrders();
  }

  @override
  Future<Order> createOrder(Order order) async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 600));
    _mockDatabase.addOrder(order);
    return order;
  }

  @override
  Future<Order> confirmReceipt(String orderId) async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 400));
    _mockDatabase.updateOrderStatus(orderId, OrderStatus.completed);
    return _mockDatabase.getOrders().firstWhere((o) => o.id == orderId);
  }
}
