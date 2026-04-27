import 'package:flutter/foundation.dart';
import 'http_service.dart';

class SellerShippingService extends ChangeNotifier {
  static final SellerShippingService _instance = SellerShippingService._internal();
  factory SellerShippingService() => _instance;
  SellerShippingService._internal();

  final HttpService _httpService = HttpService();

  bool _isLoading = false;
  String? _errorMessage;

  List<Map<String, dynamic>> _pendingOrders = [];
  List<Map<String, dynamic>> _shippedOrders = [];
  List<String> _cities = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Map<String, dynamic>> get pendingOrders => _pendingOrders;
  List<Map<String, dynamic>> get shippedOrders => _shippedOrders;
  List<String> get cities => _cities;

  Future<void> loadCities() async {
    try {
      // Preferred (used by web version): /api/shipping/cities
      final r1 = await _httpService.get('/api/shipping/cities');
      final data1 = r1.data;
      if (data1 is Map<String, dynamic>) {
        final maybeCities = (data1['data'] is Map<String, dynamic>)
            ? (data1['data'] as Map<String, dynamic>)['cities']
            : data1['cities'];
        if (maybeCities is List) {
          _cities = maybeCities.map((e) {
            if (e is Map) {
              return (e['city_en'] ?? e['name'] ?? e['city'] ?? '').toString();
            }
            return e.toString();
          }).where((s) => s.trim().isNotEmpty).toList();
          notifyListeners();
          return;
        }
      }
    } catch (_) {
      // ignore and fallback
    }

    try {
      // Fallback: /api/user/cities
      final r2 = await _httpService.get('/api/user/cities');
      final data2 = r2.data;
      final list = (data2 is Map<String, dynamic> ? data2['cities'] : null) as List?;
      _cities = (list ?? const []).map((e) => e.toString()).where((s) => s.trim().isNotEmpty).toList();
      notifyListeners();
    } catch (_) {
      // ignore
    }
  }

  Future<void> loadPendingShipments() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _httpService.get('/api/user/seller/orders/pending-shipping');
      final data = response.data;
      final orders = (data is Map<String, dynamic> ? data['orders'] : null) as List?;
      _pendingOrders = (orders ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadShippedOrders() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _httpService.get('/api/user/seller/orders/shipped');
      final data = response.data;
      final orders = (data is Map<String, dynamic> ? data['orders'] : null) as List?;
      _shippedOrders = (orders ?? const [])
          .whereType<Map>()
          .map((e) => e.cast<String, dynamic>())
          .toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Map<String, dynamic>> createShipping({
    required String orderId,
    required Map<String, dynamic> shippingData,
  }) async {
    try {
      final response = await _httpService.post(
        '/api/user/seller/orders/$orderId/create-shipping',
        data: shippingData,
      );
      final data = response.data;
      return data is Map<String, dynamic> ? data : <String, dynamic>{};
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getShippingLabel(String orderId) async {
    final response = await _httpService.get('/api/user/seller/orders/$orderId/shipping-label');
    final data = response.data;
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> trackShipping(String orderId) async {
    final response = await _httpService.get('/api/user/seller/orders/$orderId/track-shipping');
    final data = response.data;
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  Future<Map<String, dynamic>> cancelShipping(String orderId) async {
    final response = await _httpService.post('/api/user/seller/orders/$orderId/cancel-shipping');
    final data = response.data;
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }
}

