import 'package:injectable/injectable.dart' hide Order;
import 'package:central_kitchen_fe/core/network/api_client.dart';
import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';
import 'package:central_kitchen_fe/features/kitchen/domain/repositories/kitchen_repository.dart';
import 'package:central_kitchen_fe/models/order.dart';

@Environment(Environment.prod)
@LazySingleton(as: KitchenRepository)
class ApiKitchenRepository implements KitchenRepository {
  final ApiClient _apiClient;

  ApiKitchenRepository(this._apiClient);

  @override
  Future<List<Order>> getIncomingOrders() async {
    final response = await _apiClient.get('/orders');
    final List<dynamic> jsonList =
        _apiClient.unwrapData(response.data) as List<dynamic>;
    return jsonList
        .map((item) => Order.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  String _mapStatusToBackend(OrderStatus status) {
    switch (status) {
      case OrderStatus.inProduction:
        return 'processing';
      case OrderStatus.completed:
        return 'received';
      default:
        return status.name;
    }
  }

  @override
  Future<Order> updateOrderStatus(String orderId, OrderStatus status) async {
    await _apiClient.dio.patch(
      '/orders/$orderId/status',
      data: {'status': _mapStatusToBackend(status)},
    );
    final response = await _apiClient.get('/orders/$orderId');
    final data = _apiClient.unwrapData(response.data) as Map<String, dynamic>;
    return Order.fromJson(data);
  }

  @override
  Future<Order> cancelOrder(String orderId, String reason) async {
    await _apiClient.dio.patch(
      '/orders/$orderId/status',
      data: {'status': 'cancelled', 'cancelReason': reason, 'reason': reason},
    );
    final response = await _apiClient.get('/orders/$orderId');
    final data = _apiClient.unwrapData(response.data) as Map<String, dynamic>;
    return Order.fromJson(data);
  }
}
