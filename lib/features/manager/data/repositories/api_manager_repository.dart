import 'package:injectable/injectable.dart';
import 'package:central_kitchen_fe/core/network/api_client.dart';
import 'package:central_kitchen_fe/features/manager/domain/repositories/manager_repository.dart';
import 'package:central_kitchen_fe/models/product.dart';

@Environment(Environment.prod)
@LazySingleton(as: ManagerRepository)
class ApiManagerRepository implements ManagerRepository {
  final ApiClient _apiClient;

  ApiManagerRepository(this._apiClient);

  @override
  Future<List<Product>> getCatalog() async {
    final response = await _apiClient.get('/products');
    final List<dynamic> jsonList =
        _apiClient.unwrapData(response.data) as List<dynamic>;
    return jsonList
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Product> addProduct(Product product) async {
    final response = await _apiClient.post(
      '/products',
      data: product.toBackendJson(),
    );
    final data = _apiClient.unwrapData(response.data) as Map<String, dynamic>;
    return Product.fromJson(data);
  }

  @override
  Future<Product> updateProduct(Product product) async {
    final response = await _apiClient.put(
      '/products/${product.id}',
      data: product.toBackendJson(),
    );
    final data = _apiClient.unwrapData(response.data) as Map<String, dynamic>;
    return Product.fromJson(data);
  }

  @override
  Future<Map<String, int>> getInventory() async {
    final response = await _apiClient.get('/inventory');
    final List<dynamic> list =
        _apiClient.unwrapData(response.data) as List<dynamic>;
    return {
      for (final item in list)
        (item['productId'] ?? item['ProductId']).toString():
            ((item['quantity'] ?? item['Quantity'] ?? 0) as num).toInt(),
    };
  }

  @override
  Future<void> updateInventory(String productId, int quantity) async {
    await _apiClient.put(
      '/inventory/$productId',
      data: {'quantity': quantity, 'minQuantity': 15},
    );
  }

  @override
  Future<Map<String, dynamic>> getDailyReport() async {
    final response = await _apiClient.get('/dashboard/summary');
    final data = _apiClient.unwrapData(response.data) as Map<String, dynamic>;
    final ordersByStatus =
        (data['ordersByStatus'] ??
                data['OrdersByStatus'] ??
                <String, dynamic>{})
            as Map<String, dynamic>;
    final lowStockProducts =
        (data['lowStockProducts'] ?? data['LowStockProducts'] ?? <dynamic>[])
            as List<dynamic>;

    int statusCount(String key) =>
        ((ordersByStatus[key] ?? ordersByStatus[key.toLowerCase()] ?? 0) as num)
            .toInt();

    final completed = statusCount('Received');
    final cancelled = statusCount('Cancelled');
    final total = ((data['totalOrders'] ?? data['TotalOrders'] ?? 0) as num)
        .toInt();

    return {
      'totalOrders': total,
      'completedOrders': completed,
      'cancelledOrders': cancelled,
      'activeOrders': total - completed - cancelled,
      'totalRevenue':
          ((data['totalRevenue'] ?? data['TotalRevenue'] ?? 0) as num)
              .toDouble(),
      'lowStockItems': lowStockProducts.length,
      'ordersByStatus': ordersByStatus,
      'lowStockProducts': lowStockProducts,
    };
  }
}
