import 'package:central_kitchen_fe/models/order.dart';
import 'package:central_kitchen_fe/models/product.dart';

abstract class StoreRepository {
  Future<List<Product>> getMenuList();
  Future<List<Order>> getOrderList();
  Future<Order> createOrder(Order order);
  Future<Order> confirmReceipt(String orderId);
}
