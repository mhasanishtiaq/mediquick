import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/customer.dart';
import '../services/api_service.dart';

class CustomerProvider extends ChangeNotifier {
  final _dio = ApiService().dio;

  List<Customer> _customers = [];
  bool _isLoading = false;
  String _error = '';
  String _searchQuery = '';

  List<Customer> get customers => _customers;
  bool get isLoading => _isLoading;
  String get error => _error;

  List<Customer> get filtered {
    if (_searchQuery.isEmpty) return _customers;
    final q = _searchQuery.toLowerCase();
    return _customers
        .where((c) =>
            c.name.toLowerCase().contains(q) ||
            c.phone.contains(q) ||
            c.city.toLowerCase().contains(q))
        .toList();
  }

  Future<void> load({bool refresh = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    _error = '';
    notifyListeners();
    try {
      final resp = await _dio.get('/api/customers');
      final List data = resp.data['data'] as List;
      _customers = data.map((j) => Customer.fromJson(j as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Failed to load customers';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearch(String q) {
    _searchQuery = q;
    notifyListeners();
  }

  Future<Customer?> createCustomer(Map<String, dynamic> data) async {
    try {
      final resp = await _dio.post('/api/customers', data: data);
      final c = Customer.fromJson(resp.data['data'] as Map<String, dynamic>);
      _customers.insert(0, c);
      notifyListeners();
      return c;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Failed to create customer';
      notifyListeners();
      return null;
    }
  }

  Future<Customer?> updateCustomer(int id, Map<String, dynamic> data) async {
    try {
      final resp = await _dio.put('/api/customers/$id', data: data);
      final updated = Customer.fromJson(resp.data['data'] as Map<String, dynamic>);
      final idx = _customers.indexWhere((c) => c.id == id);
      if (idx >= 0) _customers[idx] = updated;
      notifyListeners();
      return updated;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Failed to update customer';
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteCustomer(int id) async {
    try {
      await _dio.delete('/api/customers/$id');
      _customers.removeWhere((c) => c.id == id);
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Failed to delete customer';
      notifyListeners();
      return false;
    }
  }

  Customer? getById(int id) =>
      _customers.cast<Customer?>().firstWhere((c) => c?.id == id, orElse: () => null);

  void clearError() { _error = ''; notifyListeners(); }
}
