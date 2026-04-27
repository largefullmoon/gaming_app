import 'dart:convert';
import 'package:flutter/foundation.dart' hide Category;
import '../models/user_model.dart' as UserModel;
import '../models/ad_model.dart' hide PaginatedResponse;
import '../models/app_models.dart';
import '../models/paginated_response.dart';
import '../config/api_config.dart';
import 'http_service.dart';

class AdminService extends ChangeNotifier {
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal();

  final HttpService _httpService = HttpService();
  
  bool _isLoading = false;
  Map<String, dynamic>? _dashboardStats;
  
  bool get isLoading => _isLoading;
  Map<String, dynamic>? get dashboardStats => _dashboardStats;

  // Dashboard Stats
  Future<Map<String, dynamic>> getDashboardStats({String period = 'week'}) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await _httpService.get(
        '/admin/dashboard/stats',
        queryParameters: {'period': period},
      );

      _dashboardStats = response.data;
      return _dashboardStats!;
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // User Management
  Future<PaginatedResponse<UserModel.User>> getUsers({
    int page = 1,
    int limit = 20,
    String? search,
    String? role,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (search != null && search.isNotEmpty) 'search': search,
        if (role != null && role.isNotEmpty) 'role': role,
      };

      final response = await _httpService.get(
        '/admin/users',
        queryParameters: queryParams,
      );

      return PaginatedResponse.fromJson(
        response.data,
        (json) => UserModel.User.fromJson(json),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel.User> getUserById(String userId) async {
    try {
      final response = await _httpService.get('/admin/users/$userId');
      return UserModel.User.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUserStatus(String userId, String status) async {
    try {
      await _httpService.put('/admin/users/$userId/status', data: {
        'status': status,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      await _httpService.delete('/admin/users/$userId');
    } catch (e) {
      rethrow;
    }
  }

  // Order Management
  Future<PaginatedResponse<Order>> getOrders({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
      };

      final response = await _httpService.get(
        '/admin/orders',
        queryParameters: queryParams,
      );

      return PaginatedResponse.fromJson(
        response.data,
        (json) => Order.fromJson(json),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Order> getOrderById(String orderId) async {
    try {
      final response = await _httpService.get('/admin/orders/$orderId');
      return Order.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateOrderStatus(String orderId, String status, {String? notes}) async {
    try {
      await _httpService.put('/admin/orders/$orderId/status', data: {
        'status': status,
        if (notes != null) 'notes': notes,
      });
    } catch (e) {
      rethrow;
    }
  }

  // Ad Management
  Future<PaginatedResponse<Ad>> getAds({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
    String? category,
  }) async {
    try {
      final queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
        if (status != null && status.isNotEmpty) 'status': status,
        if (search != null && search.isNotEmpty) 'search': search,
        if (category != null && category.isNotEmpty) 'category': category,
      };

      final response = await _httpService.get(
        '/admin/ads',
        queryParameters: queryParams,
      );

      return PaginatedResponse.fromJson(
        response.data,
        (json) => Ad.fromJson(json),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateAdStatus(String adId, String status, {String? reason}) async {
    try {
      await _httpService.put('/admin/ads/$adId/status', data: {
        'status': status,
        if (reason != null) 'reason': reason,
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteAd(String adId) async {
    try {
      await _httpService.delete('/admin/ads/$adId');
    } catch (e) {
      rethrow;
    }
  }

  // Category Management
  Future<List<Category>> getCategories() async {
    try {
      final response = await _httpService.get('/admin/categories');
      return (response.data as List)
          .map((item) => Category.fromJson(item))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Category> createCategory(Map<String, dynamic> categoryData) async {
    try {
      final response = await _httpService.post('/admin/categories', data: categoryData);
      return Category.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Category> updateCategory(String categoryId, Map<String, dynamic> categoryData) async {
    try {
      final response = await _httpService.put('/admin/categories/$categoryId', data: categoryData);
      return Category.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _httpService.delete('/admin/categories/$categoryId');
    } catch (e) {
      rethrow;
    }
  }

  // Platform Management
  Future<List<Platform>> getPlatforms() async {
    try {
      final response = await _httpService.get('/admin/platforms');
      return (response.data as List)
          .map((item) => Platform.fromJson(item))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  Future<Platform> createPlatform(Map<String, dynamic> platformData) async {
    try {
      final response = await _httpService.post('/admin/platforms', data: platformData);
      return Platform.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Platform> updatePlatform(String platformId, Map<String, dynamic> platformData) async {
    try {
      final response = await _httpService.put('/admin/platforms/$platformId', data: platformData);
      return Platform.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePlatform(String platformId) async {
    try {
      await _httpService.delete('/admin/platforms/$platformId');
    } catch (e) {
      rethrow;
    }
  }

  // Reports
  Future<Map<String, dynamic>> getRevenueTrends({
    String period = 'month',
    String? category,
  }) async {
    try {
      final queryParams = {
        'period': period,
        if (category != null && category.isNotEmpty) 'category': category,
      };

      final response = await _httpService.get(
        '/admin/reports/revenue-trends',
        queryParameters: queryParams,
      );

      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getUserGrowth({String period = 'month'}) async {
    try {
      final response = await _httpService.get(
        '/admin/reports/user-growth',
        queryParameters: {'period': period},
      );

      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getTopCategories({String period = 'month'}) async {
    try {
      final response = await _httpService.get(
        '/admin/reports/top-categories',
        queryParameters: {'period': period},
      );

      return response.data;
    } catch (e) {
      rethrow;
    }
  }
}
