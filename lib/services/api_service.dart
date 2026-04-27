import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _token;
  
  // Get stored token
  Future<String?> getToken() async {
    if (_token != null) return _token;
    
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    return _token;
  }

  // Save token
  Future<void> saveToken(String token) async {
    _token = token;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // Clear token
  Future<void> clearToken() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  // Get headers with optional authorization
  Map<String, String> _getHeaders({bool needsAuth = false}) {
    Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (needsAuth && _token != null) {
      headers['Authorization'] = 'Bearer $_token';
    }

    return headers;
  }

  // Generic GET request
  Future<Map<String, dynamic>> get(String endpoint, {bool needsAuth = false}) async {
    try {
      await getToken(); // Ensure token is loaded
      
      final response = await http.get(
        Uri.parse(endpoint),
        headers: _getHeaders(needsAuth: needsAuth),
      ).timeout(ApiConfig.RECEIVE_TIMEOUT);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Generic POST request
  Future<Map<String, dynamic>> post(String endpoint, {Map<String, dynamic>? body, bool needsAuth = false}) async {
    try {
      await getToken(); // Ensure token is loaded
      
      final response = await http.post(
        Uri.parse(endpoint),
        headers: _getHeaders(needsAuth: needsAuth),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(ApiConfig.SEND_TIMEOUT);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Generic PUT request
  Future<Map<String, dynamic>> put(String endpoint, {Map<String, dynamic>? body, bool needsAuth = false}) async {
    try {
      await getToken(); // Ensure token is loaded
      
      final response = await http.put(
        Uri.parse(endpoint),
        headers: _getHeaders(needsAuth: needsAuth),
        body: body != null ? jsonEncode(body) : null,
      ).timeout(ApiConfig.SEND_TIMEOUT);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Generic DELETE request
  Future<Map<String, dynamic>> delete(String endpoint, {bool needsAuth = false}) async {
    try {
      await getToken(); // Ensure token is loaded
      
      final response = await http.delete(
        Uri.parse(endpoint),
        headers: _getHeaders(needsAuth: needsAuth),
      ).timeout(ApiConfig.RECEIVE_TIMEOUT);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // Handle HTTP response
  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return jsonDecode(response.body);
      } catch (e) {
        return {'message': 'Success', 'data': response.body};
      }
    } else {
      try {
        final errorBody = jsonDecode(response.body);
        throw ApiException(
          message: errorBody['message'] ?? errorBody['msg'] ?? 'Unknown error',
          statusCode: response.statusCode,
          data: errorBody,
        );
      } catch (e) {
        throw ApiException(
          message: 'HTTP ${response.statusCode}: ${response.reasonPhrase}',
          statusCode: response.statusCode,
        );
      }
    }
  }

  // Handle errors
  Exception _handleError(dynamic error) {
    if (error is ApiException) {
      return error;
    } else if (error is SocketException) {
      return ApiException(message: 'No internet connection');
    } else if (error is HttpException) {
      return ApiException(message: 'Server error');
    } else {
      return ApiException(message: error.toString());
    }
  }

  // Health check
  Future<bool> healthCheck() async {
    try {
      final response = await get(General.HEALTH);
      return response['status'] == 'healthy';
    } catch (e) {
      return false;
    }
  }
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message';
}
