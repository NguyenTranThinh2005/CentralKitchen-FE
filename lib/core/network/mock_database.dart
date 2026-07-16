import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:injectable/injectable.dart' hide Order;
import 'package:central_kitchen_fe/models/order.dart';
import 'package:central_kitchen_fe/models/product.dart';
import 'package:central_kitchen_fe/models/user.dart';
import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';

@lazySingleton
class MockDatabase {
  final List<Product> _products = [];
  final List<Order> _orders = [];
  final Map<String, int> _inventory = {};
  bool _initialized = false;

  Future<void> ensureInitialized() async {
    if (_initialized) return;

    try {
      // Load products
      final menuString = await rootBundle.loadString('assets/mock_data/menu_list.json');
      final List<dynamic> menuJson = json.decode(menuString) as List<dynamic>;
      _products.clear();
      for (final item in menuJson) {
        final product = Product.fromJson(item as Map<String, dynamic>);
        _products.add(product);
        // Initialize inventory with 100 units for each product
        _inventory[product.id] = 100;
      }

      // Load orders
      final orderString = await rootBundle.loadString('assets/mock_data/order_list.json');
      final List<dynamic> orderJson = json.decode(orderString) as List<dynamic>;
      _orders.clear();
      for (final item in orderJson) {
        _orders.add(Order.fromJson(item as Map<String, dynamic>));
      }
      _initialized = true;
    } catch (e) {
      // Fallback in case loading assets fails (e.g., during tests)
      _products.addAll([
        const Product(id: 'p1', name: 'Bánh Mì Pate', description: 'Bánh mì giòn nóng hổi kẹp pate thơm lừng và rau thơm', price: 25000, imageUrl: '', isAvailable: true),
        const Product(id: 'p2', name: 'Cà Phê Sữa Đá', description: 'Cà phê Robusta đậm chất Việt kết hợp sữa đặc ngọt béo', price: 29000, imageUrl: '', isAvailable: true),
        const Product(id: 'p3', name: 'Trà Đào Cam Sả', description: 'Trà đào thanh mát với lát cam vàng và sả tươi thơm nhẹ', price: 39000, imageUrl: '', isAvailable: true),
        const Product(id: 'p4', name: 'Croissant Trứng Muối', description: 'Bánh sừng bò ngàn lớp nhân trứng muối tan chảy béo ngậy', price: 35000, imageUrl: '', isAvailable: false),
      ]);
      for (final p in _products) {
        _inventory[p.id] = 100;
      }
      _initialized = true;
    }
  }

  // Auth helper: 3 mock accounts
  final List<Map<String, dynamic>> _mockAccounts = [
    {
      'email': 'store@ck.com',
      'password': 'store',
      'user': {
        'id': 'u_store_1',
        'name': 'Store Staff A',
        'email': 'store@ck.com',
        'role': 'storeStaff',
        'storeId': 'store_district_1',
      }
    },
    {
      'email': 'kitchen@ck.com',
      'password': 'kitchen',
      'user': {
        'id': 'u_kitchen_1',
        'name': 'Kitchen Operator B',
        'email': 'kitchen@ck.com',
        'role': 'kitchenStaff',
      }
    },
    {
      'email': 'manager@ck.com',
      'password': 'manager',
      'user': {
        'id': 'u_manager_1',
        'name': 'Main Manager C',
        'email': 'manager@ck.com',
        'role': 'manager',
      }
    }
  ];

  Future<User?> authenticate(String email, String password) async {
    await ensureInitialized();
    final account = _mockAccounts.firstWhere(
      (acc) => acc['email'] == email.trim().toLowerCase() && acc['password'] == password,
      orElse: () => {},
    );
    if (account.isEmpty) return null;
    return User.fromJson(account['user'] as Map<String, dynamic>);
  }

  // Store Products Catalog
  List<Product> getProducts() {
    return List.from(_products);
  }

  // Update catalog availability
  void toggleProductAvailability(String productId) {
    final idx = _products.indexWhere((p) => p.id == productId);
    if (idx != -1) {
      final p = _products[idx];
      _products[idx] = Product(
        id: p.id,
        name: p.name,
        description: p.description,
        price: p.price,
        imageUrl: p.imageUrl,
        isAvailable: !p.isAvailable,
      );
    }
  }

  // Add/Edit Product
  void saveProduct(Product product) {
    final idx = _products.indexWhere((p) => p.id == product.id);
    if (idx != -1) {
      _products[idx] = product;
    } else {
      _products.add(product);
      _inventory[product.id] = 100; // Default stock
    }
  }

  // Store & Kitchen Orders
  List<Order> getOrders() {
    return List.from(_orders);
  }

  void addOrder(Order order) {
    _orders.insert(0, order);
  }

  void updateOrderStatus(String orderId, OrderStatus status) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      final oldOrder = _orders[idx];
      _orders[idx] = Order(
        id: oldOrder.id,
        status: status,
        items: oldOrder.items,
        storeId: oldOrder.storeId,
        kitchenId: oldOrder.kitchenId,
        createdAt: oldOrder.createdAt,
      );

      // Deduct inventory when transitioning to SHIPPING
      if (status == OrderStatus.shipping) {
        for (final item in oldOrder.items) {
          final currentStock = _inventory[item.product.id] ?? 0;
          _inventory[item.product.id] = (currentStock - item.quantity).clamp(0, 999999);
        }
      }
    }
  }

  // Inventory list
  Map<String, int> getInventory() {
    return Map.from(_inventory);
  }

  void updateInventory(String productId, int newQty) {
    _inventory[productId] = newQty;
  }

  void deleteProduct(String productId) {
    _products.removeWhere((p) => p.id == productId);
    _inventory.remove(productId);
  }
}
