import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/medicine.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import '../services/api_service.dart';

class OrderProvider extends ChangeNotifier {
  final _dio = ApiService().dio;

  bool _isLoading = false;
  bool _isOffline = false;
  String _error = '';

  // In-progress order (before save)
  String _currentStoreName = '';
  int? _currentCustomerId;
  String _pendingNotes = '';
  final List<OrderItem> _currentOrderItems = [];

  // Today's saved orders
  List<Order> _dailyOrders = [];

  // Recent store names (built from saved orders)
  final List<String> _storeHistory = [];

  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  String get error => _error;
  String get currentStoreName => _currentStoreName;
  int? get currentCustomerId => _currentCustomerId;
  String get pendingNotes => _pendingNotes;
  List<OrderItem> get currentOrderItems => List.unmodifiable(_currentOrderItems);
  double get currentOrderTotal => _currentOrderItems.fold(0.0, (s, i) => s + i.subtotal);
  int get currentOrderItemCount => _currentOrderItems.length;
  int get currentOrderTotalUnits => _currentOrderItems.fold(0, (s, i) => s + i.quantity);
  List<Order> get dailyOrders => List.unmodifiable(_dailyOrders);
  double get dailyTotal => _dailyOrders.fold(0.0, (s, o) => s + o.totalAmount);
  int get dailyStoreCount => _dailyOrders.length;
  List<String> get storeHistory => List.unmodifiable(_storeHistory);

  void _updateStoreHistory() {
    final names = _dailyOrders.map((o) => o.storeName).where((n) => n.isNotEmpty).toList();
    for (final name in names.reversed) {
      _storeHistory.remove(name);
      _storeHistory.insert(0, name);
    }
    if (_storeHistory.length > 20) _storeHistory.removeRange(20, _storeHistory.length);
  }

  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  String dateKey(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> resetAll() async {
    for (final order in List<Order>.from(_dailyOrders)) {
      if (order.id != null) {
        try { await _dio.delete('/api/orders/${order.id}'); } catch (_) {}
      }
    }
    _dailyOrders.clear();
    _updateStoreHistory();
    notifyListeners();
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    await loadTodayOrders();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadTodayOrders() async {
    try {
      final resp = await _dio.get('/api/orders', queryParameters: {'date_key': _todayKey()});
      final List data = resp.data['data'] as List;
      _dailyOrders = data.map((j) => Order.fromJson(j as Map<String, dynamic>, [])).toList();
      _updateStoreHistory();
      _isOffline = false;
    } on DioException {
      _isOffline = true;
    }
    notifyListeners();
  }

  Future<List<Order>> loadOrdersByDate(String dateKey) async {
    try {
      final resp = await _dio.get('/api/orders', queryParameters: {'date_key': dateKey});
      final List data = resp.data['data'] as List;
      return data.map((j) => Order.fromJson(j as Map<String, dynamic>, [])).toList();
    } on DioException {
      return [];
    }
  }

  Future<Order?> getOrderDetail(int id) async {
    try {
      final resp = await _dio.get('/api/orders/$id');
      final json = resp.data['data'] as Map<String, dynamic>;
      final itemsJson = json['items'] as List? ?? [];
      final items = itemsJson.map((ij) {
        final med = Medicine.fromJson({
          'id': ij['medicine_id'],
          'name': ij['medicine_name'] ?? '',
          'price': ij['unit_price'],
          'category': ij['category'] ?? '',
          'unit': ij['unit'] ?? 'tablet',
        });
        return OrderItem.fromJson(ij as Map<String, dynamic>, med);
      }).toList();
      return Order.fromJson(json, items);
    } on DioException {
      return null;
    }
  }

  // ── Current order management ────────────────────────────────────────────────

  void startOrder(String storeName, {int? customerId}) {
    _currentStoreName = storeName.trim();
    _currentCustomerId = customerId;
    _pendingNotes = '';
    _currentOrderItems.clear();
    notifyListeners();
  }

  void setNotes(String notes) {
    _pendingNotes = notes;
    notifyListeners();
  }

  void setCustomer(int? customerId) {
    _currentCustomerId = customerId;
    notifyListeners();
  }

  void addToOrder(Medicine medicine, int quantity) {
    if (quantity <= 0) return;
    final idx = _currentOrderItems.indexWhere((i) => i.medicine.id == medicine.id);
    if (idx >= 0) {
      _currentOrderItems[idx].quantity = quantity;
    } else {
      _currentOrderItems.add(OrderItem(medicine: medicine, quantity: quantity));
    }
    notifyListeners();
  }

  void removeFromOrder(int medicineId) {
    _currentOrderItems.removeWhere((i) => i.medicine.id == medicineId);
    notifyListeners();
  }

  bool isInOrder(int medicineId) =>
      _currentOrderItems.any((i) => i.medicine.id == medicineId);

  int getQuantityInOrder(int medicineId) =>
      _currentOrderItems
          .cast<OrderItem?>()
          .firstWhere((i) => i?.medicine.id == medicineId, orElse: () => null)
          ?.quantity ?? 0;

  Future<Order?> saveOrder() async {
    if (_currentOrderItems.isEmpty) return null;
    try {
      final payload = {
        'store_name': _currentStoreName,
        'customer_id': _currentCustomerId,
        'notes': _pendingNotes,
        'items': _currentOrderItems.map((i) => i.toJson()).toList(),
      };
      final resp = await _dio.post('/api/orders', data: payload);
      final json = resp.data['data'] as Map<String, dynamic>;
      final itemsJson = json['items'] as List? ?? [];
      final items = itemsJson.map((ij) {
        final med = Medicine.fromJson({
          'id': ij['medicine_id'],
          'name': ij['medicine_name'] ?? '',
          'price': ij['unit_price'],
          'category': ij['category'] ?? '',
          'unit': ij['unit'] ?? 'tablet',
        });
        return OrderItem.fromJson(ij as Map<String, dynamic>, med);
      }).toList();
      final order = Order.fromJson(json, items);
      _dailyOrders.insert(0, order);
      _updateStoreHistory();
      _currentStoreName = '';
      _currentCustomerId = null;
      _pendingNotes = '';
      _currentOrderItems.clear();
      _isOffline = false;
      notifyListeners();
      return order;
    } on DioException catch (e) {
      _isOffline = true;
      _error = e.response?.data?['message'] ?? 'Failed to save order';
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateOrderStatus(int orderId, String status) async {
    try {
      await _dio.patch('/api/orders/$orderId/status', data: {'status': status});
      final idx = _dailyOrders.indexWhere((o) => o.id == orderId);
      if (idx >= 0) {
        final old = _dailyOrders[idx];
        _dailyOrders[idx] = Order.fromJson({
          'id': old.id,
          'user_id': old.userId,
          'customer_id': old.customerId,
          'store_name': old.storeName,
          'invoice_no': old.invoiceNo,
          'status': status,
          'total_amount': old.totalAmount,
          'discount_total': old.discountTotal,
          'notes': old.notes,
          'created_at': old.date.toIso8601String(),
          'date_key': old.dateKey,
          'customer_name': old.customerName,
        }, old.items);
      }
      notifyListeners();
      return true;
    } on DioException {
      return false;
    }
  }

  Future<bool> deleteOrder(int orderId) async {
    try {
      await _dio.delete('/api/orders/$orderId');
      _dailyOrders.removeWhere((o) => o.id == orderId);
      notifyListeners();
      return true;
    } on DioException {
      return false;
    }
  }

  void clearLocalState() {
    _currentStoreName = '';
    _currentCustomerId = null;
    _pendingNotes = '';
    _currentOrderItems.clear();
    _dailyOrders.clear();
    _isOffline = false;
    notifyListeners();
  }

  void clearError() { _error = ''; notifyListeners(); }
}
