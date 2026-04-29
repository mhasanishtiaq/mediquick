// lib/models/order_item.dart
// Model representing a single item (medicine + quantity) in an order

import 'medicine.dart';

class OrderItem {
  final Medicine medicine;
  int quantity;

  OrderItem({
    required this.medicine,
    required this.quantity,
  });

  /// Computed subtotal for this item
  double get subtotal => medicine.price * quantity;
}
