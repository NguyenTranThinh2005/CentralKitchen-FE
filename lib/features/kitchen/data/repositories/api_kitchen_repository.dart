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
    final List<dynamic> jsonList = response.data as List<dynamic>;
    return jsonList.map((item) => Order.fromJson(item as Map<String, dynamic>)).toList();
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
    final response = await _apiClient.dio.patch(
      '/orders/$orderId/status',
      data: {
        'status': _mapStatusToBackend(status),
      },
    );
    return Order.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<Order> cancelOrder(String orderId, String reason) async {
    final response = await _apiClient.dio.patch(
      '/orders/$orderId/status',
      data: {
        'status': 'cancelled',
        'cancelReason': reason,
        'reason': reason,
      },
    );
    return Order.fromJson(response.data as Map<String, dynamic>);
  }
}
