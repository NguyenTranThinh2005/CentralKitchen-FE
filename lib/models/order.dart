import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';
import 'package:central_kitchen_fe/models/product.dart';

class OrderItem {
  final Product product;
  final int quantity;
  final String? note;

  const OrderItem({
    required this.product,
    required this.quantity,
    this.note,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    try {
      final dynamic productRaw = json['product'];
      Product productVal;
      if (productRaw is Map<String, dynamic>) {
        productVal = Product.fromJson(productRaw);
      } else {
        // Flat properties fallback from backend OrderItemDto
        final prodId = (json['productId'] ?? json['ProductId'] ?? '').toString();
        final prodName = (json['productName'] ?? json['ProductName'] ?? '').toString();
        final unitPrice = ((json['unitPrice'] ?? json['UnitPrice'] ?? json['price'] ?? 0) as num).toDouble();
        productVal = Product(
          id: prodId,
          name: prodName,
          description: '',
          price: unitPrice,
          imageUrl: '',
          isAvailable: true,
        );
      }

      return OrderItem(
        product: productVal,
        quantity: (json['quantity'] ?? json['Quantity'] ?? 0) as int,
        note: json['note'] as String?,
      );
    } catch (e) {
      throw FormatException('Lỗi parse OrderItem: $e. JSON: $json');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'note': note,
    };
  }
}

class Order {
  final String id;
  final OrderStatus status;
  final List<OrderItem> items;
  final String storeId;
  final String kitchenId;
  final DateTime createdAt;

  const Order({
    required this.id,
    required this.status,
    required this.items,
    required this.storeId,
    required this.kitchenId,
    required this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    try {
      final id = (json['id'] ?? json['orderId'] ?? json['OrderId'] ?? '').toString();
      
      final statusStr = (json['status'] as String? ?? 'pending').toLowerCase();
      OrderStatus statusVal = OrderStatus.pending;
      if (statusStr == 'created' || statusStr == 'pending') {
        statusVal = OrderStatus.pending;
      } else if (statusStr == 'inproduction' || statusStr == 'in_production' || statusStr == 'in production' || statusStr == 'processing') {
        statusVal = OrderStatus.processing;
      } else if (statusStr == 'completed' || statusStr == 'received') {
        statusVal = OrderStatus.received;
      } else {
        for (final val in OrderStatus.values) {
          if (val.name.toLowerCase() == statusStr) {
            statusVal = val;
            break;
          }
        }
      }

      final rawItems = (json['items'] ?? json['orderItems'] ?? json['OrderItems']) as List<dynamic>? ?? [];
      final items = rawItems
          .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
          .toList();

      final storeId = (json['store_id'] ?? json['storeId'] ?? json['StoreId'] ?? '').toString();
      final kitchenId = (json['kitchen_id'] ?? json['kitchenId'] ?? json['KitchenId'] ?? '').toString();
      
      final rawDate = json['created_at'] ?? json['createdAt'] ?? json['CreatedAt'];
      final createdAt = rawDate != null ? DateTime.parse(rawDate.toString()) : DateTime.now();

      return Order(
        id: id,
        status: statusVal,
        items: items,
        storeId: storeId,
        kitchenId: kitchenId,
        createdAt: createdAt,
      );
    } catch (e) {
      throw FormatException('Lỗi parse Order: $e. JSON: $json');
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status.name.toUpperCase(),
      'items': items.map((item) => item.toJson()).toList(),
      'storeId': storeId,
      'kitchenId': kitchenId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  /// Calculates the total cost of the order.
  double get totalAmount {
    return items.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));
  }
}
