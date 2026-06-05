import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../data/medicines_data.dart';
import '../models/medicine.dart';
import '../services/api_service.dart';

class MedicineProvider extends ChangeNotifier {
  final _dio = ApiService().dio;

  List<Medicine> _medicines = [];
  bool _isLoading = false;
  String _error = '';
  String _searchQuery = '';
  String _selectedCategory = '';
  int _page = 1;
  bool _hasMore = true;

  List<Medicine> get medicines => _medicines;
  bool get isLoading => _isLoading;
  String get error => _error;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get hasMore => _hasMore;

  List<String> get categories {
    final cats = _medicines.map((m) => m.category).toSet().toList()..sort();
    return cats;
  }

  Future<void> load({bool refresh = false}) async {
    if (refresh) {
      _page = 1;
      _hasMore = true;
      _medicines = [];
    }
    if (!_hasMore || _isLoading) return;
    _isLoading = true;
    _error = '';
    notifyListeners();
    try {
      final resp = await _dio.get('/api/medicines', queryParameters: {
        if (_searchQuery.isNotEmpty) 'q': _searchQuery,
        if (_selectedCategory.isNotEmpty) 'category': _selectedCategory,
        'page': _page,
        'limit': 50,
      });
      final List data = resp.data['data'] as List;
      final pagination = resp.data['pagination'];
      final fetched = data.map((j) => Medicine.fromJson(j as Map<String, dynamic>)).toList();
      if (refresh) {
        _medicines = fetched;
      } else {
        _medicines.addAll(fetched);
      }
      _page++;
      _hasMore = _page <= (pagination['pages'] as int? ?? 1);
    } on DioException catch (e) {
      if ((e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.sendTimeout) &&
          _medicines.isEmpty) {
        _medicines = List.from(kMedicineList);
        _hasMore = false;
      } else {
        _error = e.response?.data?['message'] ?? 'Failed to load medicines';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearch(String q) {
    _searchQuery = q;
    load(refresh: true);
  }

  void setCategory(String cat) {
    _selectedCategory = cat;
    load(refresh: true);
  }

  Future<Medicine?> createMedicine(Map<String, dynamic> data) async {
    try {
      final resp = await _dio.post('/api/medicines', data: data);
      final m = Medicine.fromJson(resp.data['data'] as Map<String, dynamic>);
      _medicines.insert(0, m);
      notifyListeners();
      return m;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Failed to create medicine';
      notifyListeners();
      return null;
    }
  }

  Future<Medicine?> updateMedicine(int id, Map<String, dynamic> data) async {
    try {
      final resp = await _dio.put('/api/medicines/$id', data: data);
      final updated = Medicine.fromJson(resp.data['data'] as Map<String, dynamic>);
      final idx = _medicines.indexWhere((m) => m.id == id);
      if (idx >= 0) _medicines[idx] = updated;
      notifyListeners();
      return updated;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Failed to update medicine';
      notifyListeners();
      return null;
    }
  }

  Future<bool> deleteMedicine(int id) async {
    try {
      await _dio.delete('/api/medicines/$id');
      _medicines.removeWhere((m) => m.id == id);
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _error = e.response?.data?['message'] ?? 'Failed to delete medicine';
      notifyListeners();
      return false;
    }
  }

  void clearError() { _error = ''; notifyListeners(); }
}
