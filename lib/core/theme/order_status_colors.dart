import 'package:flutter/material.dart';

/// Enum representing the standard states of an order in the F&B Supply Chain.
enum OrderStatus {
  created,
  accepted,
  inProduction,
  shipping,
  completed,
  cancelled,
}

/// A class defining the Status Color System for the application.
/// Using a premium, tailored color palette instead of browser/system defaults.
class OrderStatusColors {
  OrderStatusColors._();

  // Color Constants
  static const Color created = Color(0xFF78909C);       // Slate/Gray
  static const Color accepted = Color(0xFFFFB300);      // Amber/Yellow
  static const Color inProduction = Color(0xFF1E88E5);  // Deep Blue
  static const Color shipping = Color(0xFF4CAF50);      // Bright Green
  static const Color completed = Color(0xFF2E7D32);     // Dark Green
  static const Color cancelled = Color(0xFFE53935);     // Crimson/Red

  /// Returns the corresponding [Color] for the given [OrderStatus].
  static Color getColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.created:
        return created;
      case OrderStatus.accepted:
        return accepted;
      case OrderStatus.inProduction:
        return inProduction;
      case OrderStatus.shipping:
        return shipping;
      case OrderStatus.completed:
        return completed;
      case OrderStatus.cancelled:
        return cancelled;
    }
  }

  /// Returns the corresponding [Color] for the given raw status string.
  /// Handy when parsing directly from json before converting to enum.
  static Color getColorFromString(String statusStr) {
    final cleanStr = statusStr.trim().toLowerCase();
    switch (cleanStr) {
      case 'created':
        return created;
      case 'accepted':
        return accepted;
      case 'in production':
      case 'in_production':
      case 'inproduction':
        return inProduction;
      case 'shipping':
        return shipping;
      case 'completed':
        return completed;
      case 'cancelled':
      case 'canceled':
        return cancelled;
      default:
        return created; // Fallback
    }
  }
}

/// UI extension to simplify color fetching directly on the enum.
extension OrderStatusColorX on OrderStatus {
  Color get color => OrderStatusColors.getColor(this);
  
  String get displayName {
    switch (this) {
      case OrderStatus.created:
        return 'Created';
      case OrderStatus.accepted:
        return 'Accepted';
      case OrderStatus.inProduction:
        return 'In Production';
      case OrderStatus.shipping:
        return 'Shipping';
      case OrderStatus.completed:
        return 'Completed';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }
}
