import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final _dio = ApiService().dio;

  bool _isLoggedIn = false;
  bool _isInitialized = false;
  String _userId = '';
  String _userEmail = '';
  String _userName = '';
  double _dailyTarget = 0;

  bool get isLoggedIn => _isLoggedIn;
  bool get isInitialized => _isInitialized;
  String get userId => _userId;
  String get userEmail => _userEmail;
  double get dailyTarget => _dailyTarget;

  String get userName =>
      _userName.isNotEmpty ? _userName : (_userEmail.split('@')[0]);

  String get userInitials {
    final name = userName;
    if (name.isEmpty) return 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name[0].toUpperCase();
  }

  static const String _demoToken = 'demo_token';
  bool get isDemoMode => _userId == 'demo';

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');

    if (token != null) {
      _userId = prefs.getString('user_id') ?? '';
      _userEmail = prefs.getString('user_email') ?? '';
      _userName = prefs.getString('user_name') ?? '';
      _dailyTarget = prefs.getDouble('daily_target') ?? 0;
      _isLoggedIn = true;
    }

    _isInitialized = true;
    notifyListeners();

    // Skip server verification for demo/offline mode
    if (token != null && token != _demoToken) {
      _refreshFromServer(prefs);
    }
  }

  Future<void> _refreshFromServer(SharedPreferences prefs) async {
    try {
      final resp = await _dio.get('/api/auth/me');
      final user = resp.data['data'];
      _userId = user['id'].toString();
      _userEmail = user['email'] ?? '';
      _userName = user['name'] ?? '';
      _dailyTarget = (user['daily_target'] as num?)?.toDouble() ?? 0;
      await _saveToPrefs(prefs);
      notifyListeners();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await _clearPrefs(prefs);
        _isLoggedIn = false;
        notifyListeners();
      }
      // Network errors: silently keep cached session
    }
  }

  Future<String?> login(String email, String password) async {
    try {
      final resp = await _dio.post('/api/auth/login', data: {
        'email': email.trim(),
        'password': password,
      });
      final data = resp.data['data'];
      await _applyAuthData(data);
      return null;
    } on DioException catch (e) {
      final msg = e.response?.data?['message'];
      if (msg != null) return msg;
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        return 'Cannot reach server. Check your connection.';
      }
      return 'Login failed. Please try again.';
    }
  }

  Future<String?> signup(String name, String email, String password) async {
    try {
      final resp = await _dio.post('/api/auth/register', data: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      });
      final data = resp.data['data'];
      await _applyAuthData(data);
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        return 'An account with this email already exists.';
      }
      final msg = e.response?.data?['message'];
      if (msg != null) return msg;
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.connectionError) {
        return 'Cannot reach server. Check your connection.';
      }
      return 'Sign up failed. Please try again.';
    }
  }

  Future<void> loginDemo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', _demoToken);
    _userId = 'demo';
    _userEmail = 'hasan@gmail.com';
    _userName = 'Hasan';
    _dailyTarget = 50000;
    await _saveToPrefs(prefs);
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await _clearPrefs(prefs);
    _isLoggedIn = false;
    _userId = '';
    _userEmail = '';
    _userName = '';
    _dailyTarget = 0;
    notifyListeners();
  }

  Future<String?> updateProfile(String name) async {
    try {
      await _dio.put('/api/auth/profile', data: {
        'name': name.trim(),
        'daily_target': _dailyTarget,
      });
      _userName = name.trim();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', _userName);
      notifyListeners();
      return null;
    } on DioException {
      return 'Failed to update profile.';
    }
  }

  Future<void> setDailyTarget(double target) async {
    _dailyTarget = target;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('daily_target', target);
    try {
      await _dio.put('/api/auth/profile', data: {
        'name': _userName,
        'daily_target': target,
      });
    } catch (_) {}
  }

  // sendPasswordReset not supported without email service
  Future<String?> sendPasswordReset(String email) async {
    return 'Password reset is not available. Please contact your admin.';
  }

  Future<void> _applyAuthData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', data['token'] as String);
    _userId = data['user']['id'].toString();
    _userEmail = data['user']['email'] ?? '';
    _userName = data['user']['name'] ?? '';
    _dailyTarget = (data['user']['daily_target'] as num?)?.toDouble() ?? 0;
    await _saveToPrefs(prefs);
    _isLoggedIn = true;
    notifyListeners();
  }

  Future<void> _saveToPrefs(SharedPreferences prefs) async {
    await prefs.setString('user_id', _userId);
    await prefs.setString('user_email', _userEmail);
    await prefs.setString('user_name', _userName);
    await prefs.setDouble('daily_target', _dailyTarget);
  }

  Future<void> _clearPrefs(SharedPreferences prefs) async {
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_email');
    await prefs.remove('user_name');
    await prefs.remove('daily_target');
  }
}
