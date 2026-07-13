import 'package:injectable/injectable.dart' hide Order;
import 'package:central_kitchen_fe/core/network/api_client.dart';
import 'package:central_kitchen_fe/features/store/domain/repositories/store_repository.dart';
import 'package:central_kitchen_fe/models/order.dart';
import 'package:central_kitchen_fe/models/product.dart';

@Environment(Environment.prod)
@LazySingleton(as: StoreRepository)
class ApiStoreRepository implements StoreRepository {
  final ApiClient _apiClient;

  ApiStoreRepository(this._apiClient);

  @override
  Future<List<Product>> getMenuList() async {
    final response = await _apiClient.get('/products');
    final responseData = response.data as Map<String, dynamic>;
    final List<dynamic> jsonList = (responseData['data'] ?? responseData) as List<dynamic>;
    return jsonList.map((item) => Product.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<List<Order>> getOrderList() async {
    final response = await _apiClient.get('/orders');
    final responseData = response.data as Map<String, dynamic>;
    final List<dynamic> jsonList = (responseData['data'] ?? responseData) as List<dynamic>;
    return jsonList.map((item) => Order.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Future<Order> createOrder(Order order) async {
    final Map<String, dynamic> requestData = {
      'orderItems': order.items.map((item) {
        return {
          'productId': item.product.id,
          'quantity': item.quantity,
          'note': item.note,
        };
      }).toList(),
    };
    final response = await _apiClient.post('/orders', data: requestData);
    final responseData = response.data as Map<String, dynamic>;
    final orderData = (responseData['data'] ?? responseData) as Map<String, dynamic>;
    return Order.fromJson(orderData);
  }

  @override
  Future<Order> confirmReceipt(String orderId) async {
    final response = await _apiClient.dio.patch(
      '/orders/$orderId/status',
      data: {
        'status': 'RECEIVED',
      },
    );
    final responseData = response.data as Map<String, dynamic>;
    final orderData = (responseData['data'] ?? responseData) as Map<String, dynamic>;
    return Order.fromJson(orderData);
  }
}
