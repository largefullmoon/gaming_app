import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../utils/storage_utils.dart';
import '../models/app_models.dart';

class OrderService extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Load orders from backend
  Future<void> loadOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/orders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final ordersData = data as List<dynamic>? ?? [];
        
        _orders = ordersData.map((orderJson) => Order.fromJson(orderJson)).toList();
        _errorMessage = null;
      } else {
        final error = json.decode(response.body);
        _errorMessage = error['msg'] ?? 'Failed to load orders';
      }
    } catch (e) {
      _errorMessage = 'Error loading orders: $e';
      if (kDebugMode) {
        print('OrderService loadOrders error: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // Create order from cart
  Future<bool> createOrder({
    required String shippingAddress,
    required String paymentMethod,
    String? notes,
  }) async {
    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        _errorMessage = 'No authentication token found';
        notifyListeners();
        return false;
      }

      // First, get the current cart items
      final cartResponse = await http.get(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/cart'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (cartResponse.statusCode != 200) {
        _errorMessage = 'Failed to get cart items';
        notifyListeners();
        return false;
      }

      final cartData = json.decode(cartResponse.body);
      final cartItems = cartData['cart'] as List<dynamic>? ?? [];

      if (cartItems.isEmpty) {
        _errorMessage = 'Cart is empty';
        notifyListeners();
        return false;
      }

      // Now create the order with cart items
      final response = await http.post(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/orders'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'items': cartItems,
          'shipping_address': {
            // Backend expects an object; keep compatibility with existing UI passing a string.
            'address': shippingAddress,
          },
          'payment_method': paymentMethod,
          'notes': notes,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Reload orders to get updated data
        await loadOrders();
        return true;
      } else {
        final error = json.decode(response.body);
        _errorMessage = error['msg'] ?? 'Failed to create order';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error creating order: $e';
      notifyListeners();
      if (kDebugMode) {
        print('OrderService createOrder error: $e');
      }
      return false;
    }
  }

  // Get order details
  Future<Order?> getOrderDetails(String orderId) async {
    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        _errorMessage = 'No authentication token found';
        notifyListeners();
        return null;
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/orders/$orderId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Backend returns the order object directly
        return Order.fromJson(data);
      } else {
        final error = json.decode(response.body);
        _errorMessage = error['msg'] ?? 'Failed to get order details';
        notifyListeners();
        return null;
      }
    } catch (e) {
      _errorMessage = 'Error getting order details: $e';
      notifyListeners();
      if (kDebugMode) {
        print('OrderService getOrderDetails error: $e');
      }
      return null;
    }
  }

  // Cancel order
  Future<bool> cancelOrder(String orderId) async {
    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        _errorMessage = 'No authentication token found';
        notifyListeners();
        return false;
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/orders/$orderId/cancel'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // Reload orders to get updated data
        await loadOrders();
        return true;
      } else {
        final error = json.decode(response.body);
        _errorMessage = error['msg'] ?? 'Failed to cancel order';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error cancelling order: $e';
      notifyListeners();
      if (kDebugMode) {
        print('OrderService cancelOrder error: $e');
      }
      return false;
    }
  }

  // Get orders by status
  List<Order> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status.toLowerCase() == status.toLowerCase()).toList();
  }

  // Clear all error messages
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear orders (local only)
  void clearOrders() {
    _orders.clear();
    notifyListeners();
  }
}
