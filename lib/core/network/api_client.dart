import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:claudsoft_app/core/constants/app_constants.dart';

/// HTTP client wrapper for API requests with Laravel Sanctum auth
class ApiClient {
  final http.Client _client;
  final String _baseUrl;
  String? _authToken;

  static final ApiClient _instance = ApiClient._internal();

  /// Global API client singleton
  static ApiClient get instance => _instance;

  /// Factory constructor returns singleton
  factory ApiClient() => _instance;

  // Private named constructor for singleton
  ApiClient._internal()
      : _client = http.Client(),
        _baseUrl = AppConstants.baseUrl;

  // Private constructor for custom instances (e.g., testing)
  ApiClient._custom({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? AppConstants.baseUrl;

  /// Set auth token after login
  void setAuthToken(String token) {
    _authToken = token;
  }

  /// Clear auth token on logout
  void clearAuthToken() {
    _authToken = null;
  }

  /// Check if has auth token
  bool get hasAuthToken => _authToken != null && _authToken!.isNotEmpty;

  /// Get current auth token
  String? get authToken => _authToken;

  /// Get auth token synchronously (may be null if not loaded)
  String? get currentAuthToken => _authToken;

  /// Load token from SharedPreferences (call on app start)
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString(AppConstants.keyUserToken);
  }

  /// Save token to SharedPreferences (after login)
  Future<void> saveToken(String token) async {
    _authToken = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.keyUserToken, token);
  }

  /// Delete token from SharedPreferences (on logout)
  Future<void> deleteToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyUserToken);
  }

  /// GET request with optional auth token
  Future<ApiResponse> get(String endpoint) async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl$endpoint'),
        headers: _buildHeaders(),
      ).timeout(const Duration(seconds: AppConstants.connectionTimeout));

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'فشل الاتصال بالخادم: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// POST request with optional auth token
  Future<ApiResponse> post(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl$endpoint'),
        headers: _buildHeaders(),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(const Duration(seconds: AppConstants.connectionTimeout));

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'فشل الاتصال بالخادم: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// PUT request with auth token
  Future<ApiResponse> put(
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    try {
      final response = await _client.put(
        Uri.parse('$_baseUrl$endpoint'),
        headers: _buildHeaders(),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(const Duration(seconds: AppConstants.connectionTimeout));

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'فشل الاتصال بالخادم: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// DELETE request with auth token
  Future<ApiResponse> delete(String endpoint) async {
    try {
      final response = await _client.delete(
        Uri.parse('$_baseUrl$endpoint'),
        headers: _buildHeaders(),
      ).timeout(const Duration(seconds: AppConstants.connectionTimeout));

      return _handleResponse(response);
    } catch (e) {
      return ApiResponse(
        success: false,
        message: 'فشل الاتصال بالخادم: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  /// Build headers with auth token
  Map<String, String> _buildHeaders() {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (_authToken != null && _authToken!.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_authToken';
    }
    return headers;
  }

  /// Handle Laravel API response
  ApiResponse _handleResponse(http.Response response) {
    final body = response.body.isNotEmpty ? jsonDecode(response.body) : <String, dynamic>{};

    // Success response
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return ApiResponse(
        success: body['success'] ?? true,
        data: body['data'],
        message: body['message'],
        statusCode: response.statusCode,
      );
    }

    // Error response
    String message = 'حدث خطأ غير متوقع';
    if (body.containsKey('message')) {
      message = body['message'];
    } else if (body.containsKey('error')) {
      message = body['error'];
    } else if (body.containsKey('errors')) {
      // Validation errors
      final errors = body['errors'] as Map<String, dynamic>;
      final messages = errors.values.expand((e) => e as List).join(' • ');
      message = messages;
    }

    return ApiResponse(
      success: false,
      message: message,
      statusCode: response.statusCode,
      data: body,
    );
  }

  /// Dispose the client
  void dispose() {
    _client.close();
  }
}

/// API response wrapper for Laravel format
class ApiResponse {
  final bool success;
  final dynamic data;
  final String? message;
  final int statusCode;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    required this.statusCode,
  });

  bool get isUnauthorized => statusCode == 401;
  bool get isNotFound => statusCode == 404;
  bool get isValidationError => statusCode == 422;
  bool get isServerError => statusCode >= 500;

  /// Get user data from login response
  UserData? get userData {
    if (data == null || data is! Map) return null;
    final user = data['user'];
    if (user == null) return null;
    return UserData.fromJson(user as Map<String, dynamic>);
  }

  /// Get token from login response
  String? get token {
    if (data == null || data is! Map) return null;
    return data['token'] as String?;
  }
}

/// User data from API
class UserData {
  final int id;
  final String name;
  final String? nameAr;
  final String email;
  final String? avatar;

  UserData({
    required this.id,
    required this.name,
    this.nameAr,
    required this.email,
    this.avatar,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      nameAr: json['name_ar'] as String?,
      email: json['email'] as String,
      avatar: json['avatar'] as String?,
    );
  }

  String get displayName => nameAr ?? name;
}
