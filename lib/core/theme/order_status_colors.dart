import 'package:flutter/material.dart';

/// Enum representing the standard states of an order in the F&B Supply Chain.
enum OrderStatus {
  pending,
  accepted,
  processing,
  shipping,
  received,
  cancelled,
}

/// A class defining the Status Color System for the application.
/// Using a premium, tailored color palette instead of browser/system defaults.
class OrderStatusColors {
  OrderStatusColors._();

  // Color Constants
  static const Color pending = Color(0xFFFFB300);       // Yellow/Amber (Chờ duyệt - Vàng)
  static const Color accepted = Color(0xFF8E24AA);      // Purple (Đã tiếp nhận)
  static const Color processing = Color(0xFFF57C00);    // Orange (Đang làm - Cam)
  static const Color shipping = Color(0xFF1E88E5);      // Blue (Đang giao - Xanh dương)
  static const Color received = Color(0xFF2E7D32);      // Green (Hoàn thành - Xanh lá)
  static const Color cancelled = Color(0xFFE53935);     // Crimson/Red (Đã hủy - Đỏ)

  /// Returns the corresponding [Color] for the given [OrderStatus].
  static Color getColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return pending;
      case OrderStatus.accepted:
        return accepted;
      case OrderStatus.processing:
        return processing;
      case OrderStatus.shipping:
        return shipping;
      case OrderStatus.received:
        return received;
      case OrderStatus.cancelled:
        return cancelled;
    }
  }

  /// Returns the corresponding [Color] for the given raw status string.
  /// Handy when parsing directly from json before converting to enum.
  static Color getColorFromString(String statusStr) {
    final cleanStr = statusStr.trim().toLowerCase();
    switch (cleanStr) {
      case 'pending':
      case 'created':
        return pending;
      case 'accepted':
        return accepted;
      case 'processing':
      case 'in production':
      case 'in_production':
      case 'inproduction':
        return processing;
      case 'shipping':
        return shipping;
      case 'received':
      case 'completed':
        return received;
      case 'cancelled':
      case 'canceled':
        return cancelled;
      default:
        return pending; // Fallback
    }
  }
}

/// UI extension to simplify color fetching directly on the enum.
extension OrderStatusColorX on OrderStatus {
  Color get color => OrderStatusColors.getColor(this);
  
  String get displayName {
    switch (this) {
      case OrderStatus.pending:
        return 'Chờ duyệt';
      case OrderStatus.accepted:
        return 'Đã tiếp nhận';
      case OrderStatus.processing:
        return 'Đang chế biến';
      case OrderStatus.shipping:
        return 'Đang giao';
      case OrderStatus.received:
        return 'Đã hoàn thành';
      case OrderStatus.cancelled:
        return 'Đã hủy';
    }
  }
}
