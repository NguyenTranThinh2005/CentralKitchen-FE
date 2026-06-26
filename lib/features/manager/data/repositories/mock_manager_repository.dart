import 'package:injectable/injectable.dart';
import 'package:central_kitchen_fe/core/network/mock_database.dart';
import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';
import 'package:central_kitchen_fe/features/manager/domain/repositories/manager_repository.dart';
import 'package:central_kitchen_fe/models/product.dart';

@Environment(Environment.dev)
@LazySingleton(as: ManagerRepository)
class MockManagerRepository implements ManagerRepository {
  final MockDatabase _mockDatabase;

  MockManagerRepository(this._mockDatabase);

  @override
  Future<List<Product>> getCatalog() async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockDatabase.getProducts();
  }

  @override
  Future<Product> addProduct(Product product) async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 400));
    _mockDatabase.saveProduct(product);
    return product;
  }

  @override
  Future<Product> updateProduct(Product product) async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 400));
    _mockDatabase.saveProduct(product);
    return product;
  }

  @override
  Future<Map<String, int>> getInventory() async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 300));
    return _mockDatabase.getInventory();
  }

  @override
  Future<Map<String, dynamic>> getDailyReport() async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 500));
    
    final orders = _mockDatabase.getOrders();
    final inventory = _mockDatabase.getInventory();

    double totalRevenue = 0.0;
    int completedCount = 0;
    int cancelledCount = 0;
    int activeCount = 0;
    int lowStockCount = 0;

    for (final order in orders) {
      if (order.status == OrderStatus.received) {
        totalRevenue += order.totalAmount;
        completedCount++;
      } else if (order.status == OrderStatus.cancelled) {
        cancelledCount++;
      } else {
        activeCount++;
      }
    }

    inventory.forEach((productId, qty) {
      if (qty < 15) {
        lowStockCount++;
      }
    });

    return {
      'totalOrders': orders.length,
      'completedOrders': completedCount,
      'cancelledOrders': cancelledCount,
      'activeOrders': activeCount,
      'totalRevenue': totalRevenue,
      'lowStockItems': lowStockCount,
      'orders': orders.map((o) => o.toJson()).toList(),
    };
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 400));
    _mockDatabase.deleteProduct(productId);
  }

  @override
  Future<void> updateInventory(String productId, int quantity, int minQuantity) async {
    await _mockDatabase.ensureInitialized();
    await Future.delayed(const Duration(milliseconds: 300));
    _mockDatabase.updateInventory(productId, quantity);
  }
}
