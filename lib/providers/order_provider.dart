// lib/providers/order_provider.dart
// Central state management for current order and daily orders list

import 'package:flutter/foundation.dart';
import '../models/medicine.dart';
import '../models/order_item.dart';
import '../models/order.dart';

class OrderProvider extends ChangeNotifier {
  // ─── Current Order State ──────────────────────────────────────────────────
  String _currentStoreName = '';
  final List<OrderItem> _currentOrderItems = [];

  // ─── Daily Orders ─────────────────────────────────────────────────────────
  final List<Order> _dailyOrders = [];
  int _orderCounter = 1;

  // ─── Getters ──────────────────────────────────────────────────────────────
  String get currentStoreName => _currentStoreName;
  List<OrderItem> get currentOrderItems => List.unmodifiable(_currentOrderItems);

  /// Total price for the current (in-progress) order
  double get currentOrderTotal =>
      _currentOrderItems.fold(0.0, (sum, item) => sum + item.subtotal);

  /// Number of distinct medicines in the current order
  int get currentOrderItemCount => _currentOrderItems.length;

  List<Order> get dailyOrders => List.unmodifiable(_dailyOrders);

  /// Sum of all saved orders for the day
  double get dailyTotal =>
      _dailyOrders.fold(0.0, (sum, order) => sum + order.totalPrice);

  // ─── Actions ──────────────────────────────────────────────────────────────

  /// Set the store name and reset the current order
  void startOrder(String storeName) {
    _currentStoreName = storeName.trim();
    _currentOrderItems.clear();
    notifyListeners();
  }

  /// Add a medicine to the current order or update quantity if already exists
  void addToOrder(Medicine medicine, int quantity) {
    if (quantity <= 0) return;

    final existingIndex = _currentOrderItems
        .indexWhere((item) => item.medicine.id == medicine.id);

    if (existingIndex >= 0) {
      // Update quantity of existing item
      _currentOrderItems[existingIndex].quantity = quantity;
    } else {
      // Add new item
      _currentOrderItems.add(OrderItem(medicine: medicine, quantity: quantity));
    }
    notifyListeners();
  }

  /// Remove an item from the current order
  void removeFromOrder(String medicineId) {
    _currentOrderItems.removeWhere((item) => item.medicine.id == medicineId);
    notifyListeners();
  }

  /// Check if a medicine is already in the current order
  bool isInOrder(String medicineId) =>
      _currentOrderItems.any((item) => item.medicine.id == medicineId);

  /// Get the quantity of a specific medicine in the current order
  int getQuantityInOrder(String medicineId) {
    final item = _currentOrderItems
        .cast<OrderItem?>()
        .firstWhere((item) => item?.medicine.id == medicineId, orElse: () => null);
    return item?.quantity ?? 0;
  }

  /// Save current order to daily orders list
  void saveOrder() {
    if (_currentOrderItems.isEmpty) return;

    final order = Order(
      id: 'ORD-${_orderCounter.toString().padLeft(3, '0')}',
      storeName: _currentStoreName,
      items: List<OrderItem>.from(_currentOrderItems),
      date: DateTime.now(),
    );

    _dailyOrders.add(order);
    _orderCounter++;

    // Reset current order state
    _currentStoreName = '';
    _currentOrderItems.clear();
    notifyListeners();
  }

  /// Reset everything (for testing/demo purposes)
  void resetAll() {
    _currentStoreName = '';
    _currentOrderItems.clear();
    _dailyOrders.clear();
    _orderCounter = 1;
    notifyListeners();
  }
}
