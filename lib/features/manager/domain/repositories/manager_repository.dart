import 'package:central_kitchen_fe/models/product.dart';

abstract class ManagerRepository {
  Future<List<Product>> getCatalog();
  Future<Product> addProduct(Product product);
  Future<Product> updateProduct(Product product);
  Future<Map<String, int>> getInventory();
  Future<Map<String, dynamic>> getDailyReport();
  Future<void> deleteProduct(String productId);
  Future<void> updateInventory(String productId, int quantity, int minQuantity);
}
