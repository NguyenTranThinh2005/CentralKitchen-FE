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
    final responseData = response.data as Map<String, dynamic>;
    final List<dynamic> jsonList = (responseData['data'] ?? responseData) as List<dynamic>;
    return jsonList.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<Product> addProduct(Product product) async {
    final Map<String, dynamic> requestData = product.toJson();

    final idVal = requestData['id']?.toString() ?? '';
    if (idVal.isEmpty || idVal.startsWith('p_') || !idVal.contains('-')) {
      requestData.remove('id');
    }

    final response = await _apiClient.post('/products', data: requestData);
    final responseData = response.data as Map<String, dynamic>;
    final productData = (responseData['data'] ?? responseData) as Map<String, dynamic>;
    return Product.fromJson(productData);
  }

  @override
  Future<Product> updateProduct(Product product) async {
    final response = await _apiClient.put('/products/${product.id}', data: product.toJson());
    final responseData = response.data as Map<String, dynamic>;
    final productData = (responseData['data'] ?? responseData) as Map<String, dynamic>;
    return Product.fromJson(productData);
  }

  @override
  Future<Map<String, int>> getInventory() async {
    final response = await _apiClient.get('/inventory');
    final responseData = response.data as Map<String, dynamic>;
    final dynamic dataList = responseData['data'] ?? responseData;
    
    final Map<String, int> inventoryMap = {};
    if (dataList is List) {
      for (final item in dataList) {
        if (item is Map<String, dynamic>) {
          final prodId = (item['productId'] ?? item['ProductId'])?.toString();
          final qty = (item['quantity'] ?? item['Quantity']) as num?;
          if (prodId != null && qty != null) {
            inventoryMap[prodId] = qty.toInt();
          }
        }
      }
    }
    return inventoryMap;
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
