import 'package:central_kitchen_fe/core/theme/order_status_colors.dart';
import 'package:central_kitchen_fe/models/product.dart';

class OrderItem {
  final Product product;
  final int quantity;
  final String? note;

  const OrderItem({required this.product, required this.quantity, this.note});

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    final productJson = json['product'] as Map<String, dynamic>?;
    final product = productJson != null
        ? Product.fromJson(productJson)
        : Product.fromJson({
            'id': json['productId'] ?? json['ProductId'],
            'name': json['productName'] ?? json['ProductName'],
            'unitPrice': json['unitPrice'] ?? json['UnitPrice'] ?? 0,
            'description': '',
            'isActive': true,
          });

    return OrderItem(
      product: product,
      quantity: (json['quantity'] ?? json['Quantity'] ?? 0) as int,
      note: (json['note'] ?? json['Note']) as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'product': product.toJson(), 'quantity': quantity, 'note': note};
  }

  Map<String, dynamic> toBackendJson() {
    return {
      'productId': product.id,
      'quantity': quantity,
      if (note != null && note!.isNotEmpty) 'note': note,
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
    final id = (json['id'] ?? json['orderId'] ?? json['OrderId'] ?? '')
        .toString();

    final statusStr = (json['status'] as String? ?? 'created').toLowerCase();
    OrderStatus statusVal = OrderStatus.created;
    if (statusStr == 'processing') {
      statusVal = OrderStatus.inProduction;
    } else if (statusStr == 'received') {
      statusVal = OrderStatus.completed;
    } else {
      for (final val in OrderStatus.values) {
        if (val.name.toLowerCase() == statusStr ||
            val.displayName.toLowerCase() == statusStr) {
          statusVal = val;
          break;
        }
      }
    }

    final rawItems =
        (json['items'] ?? json['orderItems'] ?? json['OrderItems'])
            as List<dynamic>? ??
        [];
    final items = rawItems
        .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
        .toList();

    final storeId =
        (json['store_id'] ?? json['storeId'] ?? json['StoreId'] ?? '')
            .toString();
    final kitchenId =
        (json['kitchen_id'] ?? json['kitchenId'] ?? json['KitchenId'] ?? '')
            .toString();

    final rawDate =
        json['created_at'] ?? json['createdAt'] ?? json['CreatedAt'];
    final createdAt = rawDate != null
        ? DateTime.parse(rawDate.toString())
        : DateTime.now();

    return Order(
      id: id,
      status: statusVal,
      items: items,
      storeId: storeId,
      kitchenId: kitchenId,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    String statusBackendValue;
    switch (status) {
      case OrderStatus.inProduction:
        statusBackendValue = 'processing';
        break;
      case OrderStatus.completed:
        statusBackendValue = 'received';
        break;
      default:
        statusBackendValue = status.name;
    }

    return {
      'id': id,
      'status': statusBackendValue,
      'items': items.map((item) => item.toJson()).toList(),
      'storeId': storeId,
      'kitchenId': kitchenId,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toBackendCreateJson() {
    return {'orderItems': items.map((item) => item.toBackendJson()).toList()};
  }

  /// Calculates the total cost of the order.
  double get totalAmount {
    return items.fold(
      0.0,
      (sum, item) => sum + (item.product.price * item.quantity),
    );
  }
}
