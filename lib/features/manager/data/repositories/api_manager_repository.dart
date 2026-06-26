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
    final List<dynamic> jsonList = response.data as List<dynamic>;
    return jsonList.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<Product> addProduct(Product product) async {
    final response = await _apiClient.post('/products', data: product.toJson());
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Product> updateProduct(Product product) async {
    final response = await _apiClient.put('/products/${product.id}', data: product.toJson());
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Map<String, int>> getInventory() async {
    final response = await _apiClient.get('/inventory');
    final Map<String, dynamic> data = response.data as Map<String, dynamic>;
    return data.map((key, value) => MapEntry(key, value as int));
  }

  @override
  Future<Map<String, dynamic>> getDailyReport() async {
    final response = await _apiClient.get('/dashboard/summary');
    final responseData = response.data as Map<String, dynamic>;
    final dynamic dataField = responseData['data'];
    if (dataField is Map<String, dynamic>) {
      return dataField;
    }
    return responseData;
  }

  @override
  Future<void> deleteProduct(String productId) async {
    await _apiClient.delete('/products/$productId');
  }

  @override
  Future<void> updateInventory(String productId, int quantity, int minQuantity) async {
    await _apiClient.dio.put(
      '/inventory/$productId',
      data: {
        'quantity': quantity,
        'minQuantity': minQuantity,
      },
    );
  }
}
