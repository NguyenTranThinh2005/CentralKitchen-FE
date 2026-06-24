import 'package:central_kitchen_fe/models/order.dart';
import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';

abstract class KitchenRepository {
  Future<List<Order>> getIncomingOrders();
  Future<Order> updateOrderStatus(String orderId, OrderStatus status);
  Future<Order> cancelOrder(String orderId, String reason);
}
