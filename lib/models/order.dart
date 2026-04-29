// lib/models/order.dart
// Model representing a complete order for a medical store

import 'order_item.dart';

class Order {
  final String id;
  final String storeName;
  final List<OrderItem> items;
  final DateTime date;

  Order({
    required this.id,
    required this.storeName,
    required this.items,
    required this.date,
  });

  /// Computed total price for all items in this order
  double get totalPrice =>
      items.fold(0.0, (sum, item) => sum + item.subtotal);

  /// Total number of medicine units in this order
  int get totalItems =>
      items.fold(0, (sum, item) => sum + item.quantity);
}
