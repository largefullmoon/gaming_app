import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../utils/storage_utils.dart';

class CartItem {
  final String id;
  final String name;
  final int quantity;
  final double price;
  final String image;
  final String type;
  final String platform;
  final String condition;
  final double? discount;
  final bool inStock;

  CartItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.price,
    required this.image,
    required this.type,
    required this.platform,
    required this.condition,
    this.discount,
    required this.inStock,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    String _pickString(dynamic v) {
      final s = v?.toString().trim();
      return (s != null && s.isNotEmpty && s.toLowerCase() != 'null') ? s : '';
    }

    String pickImageFromMap(Map<String, dynamic> j, {int depth = 0}) {
      if (depth > 2) return '';

      // Common direct keys
      for (final key in const ['image', 'product_image', 'thumbnail', 'thumb', 'cover']) {
        final s = _pickString(j[key]);
        if (s.isNotEmpty) return s;
      }

      // Common list keys
      for (final key in const ['images', 'product_images']) {
        final imgs = j[key];
        if (imgs is List && imgs.isNotEmpty) {
          for (final it in imgs) {
            final s = _pickString(it);
            if (s.isNotEmpty) return s;
          }
        }
      }

      // Sometimes the item is nested under a product/ad object
      for (final key in const ['product', 'ad', 'item', 'product_details', 'productDetails']) {
        final nested = j[key];
        if (nested is Map<String, dynamic>) {
          final s = pickImageFromMap(nested, depth: depth + 1);
          if (s.isNotEmpty) return s;
        } else if (nested is Map) {
          final s = pickImageFromMap(nested.cast<String, dynamic>(), depth: depth + 1);
          if (s.isNotEmpty) return s;
        }
      }

      return '';
    }

    String pickNameFromMap(Map<String, dynamic> j) {
      for (final key in const ['name', 'title', 'product_name']) {
        final s = _pickString(j[key]);
        if (s.isNotEmpty) return s;
      }
      for (final key in const ['product', 'ad', 'item', 'product_details', 'productDetails']) {
        final nested = j[key];
        if (nested is Map<String, dynamic>) {
          final s = pickNameFromMap(nested);
          if (s.isNotEmpty) return s;
        } else if (nested is Map) {
          final s = pickNameFromMap(nested.cast<String, dynamic>());
          if (s.isNotEmpty) return s;
        }
      }
      return '';
    }

    int parseInt(dynamic v, {int fallback = 1}) {
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? fallback;
    }

    double parseDouble(dynamic v, {double fallback = 0.0}) {
      if (v is num) return v.toDouble();
      return double.tryParse(v?.toString() ?? '') ?? fallback;
    }

    return CartItem(
      id: _pickString(json['id']).isNotEmpty
          ? _pickString(json['id'])
          : _pickString(json['_id']),
      name: _pickString(json['name']).isNotEmpty ? _pickString(json['name']) : pickNameFromMap(json),
      quantity: parseInt(json['quantity'], fallback: 1),
      price: parseDouble(json['price'], fallback: 0.0),
      image: pickImageFromMap(json),
      type: _pickString(json['type']).isNotEmpty ? _pickString(json['type']) : 'Pickup',
      platform: _pickString(json['platform']),
      condition: _pickString(json['condition']),
      discount: json['discount'] is num ? (json['discount'] as num).toDouble() : double.tryParse(json['discount']?.toString() ?? ''),
      inStock: (json['inStock'] is bool) ? (json['inStock'] as bool) : (_pickString(json['inStock']).isNotEmpty ? _pickString(json['inStock']).toLowerCase() == 'true' : true),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'price': price,
      'image': image,
      'type': type,
      'platform': platform,
      'condition': condition,
      'discount': discount,
      'inStock': inStock,
    };
  }

  /// Gross line total: unit price × qty, with optional %-off discount (same rule as checkout API).
  double get lineGrossTotal {
    final base = price * quantity;
    final d = discount;
    if (d == null) return base;
    return base * (1 - d / 100);
  }
}

class CartOrder {
  final String orderId;
  final CartSeller seller;
  final List<CartItem> items;

  CartOrder({
    required this.orderId,
    required this.seller,
    required this.items,
  });

  factory CartOrder.fromJson(Map<String, dynamic> json) {
    return CartOrder(
      orderId: json['orderId'] ?? '',
      seller: CartSeller.fromJson(json['seller'] ?? {}),
      items: (json['items'] as List<dynamic>?)
          ?.map((item) => CartItem.fromJson(item))
          .toList() ?? [],
    );
  }

  double get total {
    return items.fold(0.0, (sum, item) => sum + item.lineGrossTotal);
  }
}

class CartSeller {
  final String name;
  final double rating;
  final bool verified;

  CartSeller({
    required this.name,
    required this.rating,
    required this.verified,
  });

  factory CartSeller.fromJson(Map<String, dynamic> json) {
    return CartSeller(
      name: json['name'] ?? '',
      rating: (json['rating'] ?? 4.0).toDouble(),
      verified: json['verified'] ?? false,
    );
  }
}

class CartService extends ChangeNotifier {
  List<CartOrder> _cartOrders = [];
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentSessionId;
  String? _currentPaymentId;
  Map<String, dynamic>? _lastCheckoutSession; // stores /api/user/checkout response

  List<CartOrder> get cartOrders => _cartOrders;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get currentSessionId => _currentSessionId;
  String? get currentPaymentId => _currentPaymentId;
  Map<String, dynamic>? get lastCheckoutSession => _lastCheckoutSession;
  
  int get totalItems => _cartOrders.fold(0, (sum, order) => 
    sum + order.items.fold(0, (itemSum, item) => itemSum + item.quantity));
  
  double get totalAmount => _cartOrders.fold(0.0, (sum, order) => sum + order.total);

  // Load cart from backend
  Future<void> loadCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/cart'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final cartData = data['cart'] as List<dynamic>? ?? [];
        
        _cartOrders = cartData.map((orderJson) => CartOrder.fromJson(orderJson)).toList();
        _errorMessage = null;
      } else {
        final error = json.decode(response.body);
        _errorMessage = error['msg'] ?? 'Failed to load cart';
      }
    } catch (e) {
      _errorMessage = 'Error loading cart: $e';
      if (kDebugMode) {
        print('CartService loadCart error: $e');
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add item to cart
  Future<bool> addToCart(String productId, {int quantity = 1}) async {
    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        _errorMessage = 'No authentication token found';
        notifyListeners();
        return false;
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/cart'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'productId': productId,
          'quantity': quantity,
        }),
      );

      if (response.statusCode == 200) {
        // Reload cart to get updated data
        await loadCart();
        return true;
      } else {
        final error = json.decode(response.body);
        _errorMessage = error['msg'] ?? 'Failed to add item to cart';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error adding to cart: $e';
      notifyListeners();
      if (kDebugMode) {
        print('CartService addToCart error: $e');
      }
      return false;
    }
  }

  // Update cart item quantity
  Future<bool> updateCartItem(String itemId, int quantity) async {
    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        _errorMessage = 'No authentication token found';
        notifyListeners();
        return false;
      }

      final response = await http.put(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/cart/items/$itemId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'quantity': quantity,
        }),
      );

      if (response.statusCode == 200) {
        // Reload cart to get updated data
        await loadCart();
        return true;
      } else {
        final error = json.decode(response.body);
        _errorMessage = error['msg'] ?? 'Failed to update cart item';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error updating cart item: $e';
      notifyListeners();
      if (kDebugMode) {
        print('CartService updateCartItem error: $e');
      }
      return false;
    }
  }

  // Remove item from cart
  Future<bool> removeCartItem(String itemId) async {
    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        _errorMessage = 'No authentication token found';
        notifyListeners();
        return false;
      }

      final response = await http.delete(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/cart/items/$itemId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // Reload cart to get updated data
        await loadCart();
        return true;
      } else {
        final error = json.decode(response.body);
        _errorMessage = error['msg'] ?? 'Failed to remove cart item';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error removing cart item: $e';
      notifyListeners();
      if (kDebugMode) {
        print('CartService removeCartItem error: $e');
      }
      return false;
    }
  }

  // Clear all error messages
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear cart (local only)
  void clearCart() {
    _cartOrders.clear();
    notifyListeners();
  }

  /// Create a checkout session (web-version-compatible).
  ///
  /// Backend: POST `/api/user/checkout` with:
  /// - items: cart array from `/api/user/cart`
  /// - payment_method: 'wallet' or 'card'
  Future<Map<String, dynamic>> createCheckoutSession({
    required String paymentMethod, // 'wallet' | 'card'
  }) async {
    _errorMessage = null;
    notifyListeners();

    final token = await StorageUtils.getToken();
    if (token == null) {
      throw Exception('No authentication token found');
    }
    if (_cartOrders.isEmpty) {
      throw Exception('Cart is empty');
    }

    final itemsPayload = _cartOrders
        .map((order) => {
              'orderId': order.orderId,
              'seller': {
                'name': order.seller.name,
                'rating': order.seller.rating,
                'verified': order.seller.verified,
              },
              'items': order.items
                  .map((item) => {
                        'id': item.id,
                        'name': item.name,
                        'quantity': item.quantity,
                        'price': item.price,
                        'image': item.image,
                        'type': item.type,
                        'platform': item.platform,
                        'condition': item.condition,
                        'discount': item.discount,
                        'inStock': item.inStock,
                      })
                  .toList(),
            })
        .toList();

    final response = await http.post(
      Uri.parse('${ApiConfig.API_BASE_URL}/user/checkout'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'items': itemsPayload,
        'payment_method': paymentMethod,
      }),
    );

    final decoded = json.decode(response.body);
    if (response.statusCode == 200 && decoded is Map<String, dynamic>) {
      _lastCheckoutSession = decoded;
      _currentSessionId = decoded['session_id']?.toString();
      notifyListeners();
      return decoded;
    }

    final msg = decoded is Map<String, dynamic>
        ? (decoded['msg']?.toString() ?? 'Failed to create checkout session')
        : 'Failed to create checkout session';
    throw Exception(msg);
  }

  /// Process card payment callback on backend.
  ///
  /// Backend endpoint redirects (302) to web frontend, so we MUST NOT follow redirects.
  Future<void> processCheckoutCallback({
    required String sessionId,
    required String paymentId,
    String status = 'paid',
  }) async {
    final client = http.Client();
    try {
      final uri = Uri.parse('${ApiConfig.API_BASE_URL}/user/checkout/callback').replace(
        queryParameters: {
          'session_id': sessionId,
          'payment_id': paymentId,
          'status': status,
        },
      );

      final request = http.Request('GET', uri);
      request.followRedirects = false;
      final streamed = await client.send(request);
      final code = streamed.statusCode;

      // 200 or 302 indicates backend handled it (302 is expected due to redirect to web).
      if (code != 200 && code != 302) {
        final body = await streamed.stream.bytesToString();
        throw Exception('Checkout callback failed ($code): $body');
      }
    } finally {
      client.close();
    }
  }

  /// Complete checkout after payment is confirmed/paid.
  ///
  /// Backend: POST `/api/user/checkout/complete`
  Future<bool> completeCheckout({
    required String sessionId,
    required Map<String, dynamic> shippingAddress,
  }) async {
    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        _errorMessage = 'No authentication token found';
        notifyListeners();
        return false;
      }

      final response = await http.post(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/checkout/complete'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'session_id': sessionId,
          'shipping_address': shippingAddress,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Refresh cart from backend; it should be empty after completion
        await loadCart();
        return true;
      }

      final error = json.decode(response.body);
      _errorMessage = error is Map<String, dynamic>
          ? (error['msg']?.toString() ?? 'Failed to complete checkout')
          : 'Failed to complete checkout';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = 'Error completing checkout: $e';
      notifyListeners();
      if (kDebugMode) {
        print('CartService complete checkout error: $e');
      }
      return false;
    }
  }

  // NOTE: legacy completeCheckout signature removed in favor of the new one above.

  // Purchase single item with Moyasar
  Future<bool> purchaseSingleItem({
    required String productId,
    required String buyerName,
    required String buyerEmail,
    required String? buyerMobile,
    required Function(String paymentUrl) onPaymentUrlGenerated,
    required Function(bool success, String? message) onPaymentComplete,
  }) async {
    // Backend does not expose a dedicated single-item purchase endpoint.
    // Use: add to cart -> checkout.
    _errorMessage = 'Single-item purchase is not supported. Add to cart then checkout.';
    onPaymentComplete(false, _errorMessage);
    notifyListeners();
    return false;
  }
}
