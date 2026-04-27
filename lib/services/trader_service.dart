import 'package:flutter/foundation.dart';
import '../models/app_models.dart';
import '../models/ad_model.dart';
import '../models/user_model.dart';
import '../config/api_config.dart';
import 'http_service.dart';

class TraderService extends ChangeNotifier {
  static final TraderService _instance = TraderService._internal();
  factory TraderService() => _instance;
  TraderService._internal();

  final HttpService _httpService = HttpService();
  
  TraderDashboard? _dashboard;
  List<Product> _products = [];
  List<Order> _orders = [];
  Wallet? _wallet;
  bool _isLoading = false;

  TraderDashboard? get dashboard => _dashboard;
  List<Product> get products => _products;
  List<Order> get orders => _orders;
  Wallet? get wallet => _wallet;
  bool get isLoading => _isLoading;

  Future<TraderDashboard> getDashboard({String period = 'month'}) async {
    try {
      final response = await _httpService.get(
        '/api/trader/dashboard',
        queryParameters: {'period': period},
      );
      _dashboard = TraderDashboard.fromJson(response.data);
      notifyListeners();
      return _dashboard!;
    } catch (e) {
      rethrow;
    }
  }

  Future<PaginatedResponse<Product>> getProducts({
    int page = 1,
    int limit = ApiConfig.DEFAULT_PAGE_SIZE,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      
      if (status != null) queryParams['status'] = status;

      final response = await _httpService.get(
        '/api/trader/products',
        queryParameters: queryParams,
      );

      final paginatedResponse = PaginatedResponse.fromJson(
        response.data,
        (json) => Product.fromJson(json),
        'products',
      );

      if (page == 1) {
        _products = paginatedResponse.data;
      } else {
        _products.addAll(paginatedResponse.data);
      }
      
      notifyListeners();
      return paginatedResponse;
    } catch (e) {
      rethrow;
    }
  }

  Future<PaginatedResponse<Order>> getOrders({
    int page = 1,
    int limit = ApiConfig.DEFAULT_PAGE_SIZE,
    String? status,
    String? sort,
    String? tab,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      
      if (status != null) queryParams['status'] = status;
      if (sort != null) queryParams['sort'] = sort;
      if (tab != null) queryParams['tab'] = tab;

      final response = await _httpService.get(
        '/api/trader/orders',
        queryParameters: queryParams,
      );

      final paginatedResponse = PaginatedResponse.fromJson(
        response.data,
        (json) => Order.fromJson(json),
        'orders',
      );

      if (page == 1) {
        _orders = paginatedResponse.data;
      } else {
        _orders.addAll(paginatedResponse.data);
      }
      
      notifyListeners();
      return paginatedResponse;
    } catch (e) {
      rethrow;
    }
  }

  Future<Wallet> getWallet({String period = 'month'}) async {
    try {
      final response = await _httpService.get(
        '/api/trader/wallet',
        queryParameters: {'period': period},
      );
      _wallet = Wallet.fromJson(response.data);
      notifyListeners();
      return _wallet!;
    } catch (e) {
      rethrow;
    }
  }

  Future<Product> createProduct({
    required String name,
    required String description,
    required double price,
    required String category,
    required String platform,
    required List<String> images,
    String currency = 'SAR',
  }) async {
    try {
      final response = await _httpService.post('/api/trader/products', data: {
        'name': name,
        'description': description,
        'price': price,
        'category': category,
        'platform': platform,
        'images': images,
        'currency': currency,
      });

      final product = Product.fromJson(response.data);
      _products.insert(0, product);
      notifyListeners();
      
      return product;
    } catch (e) {
      rethrow;
    }
  }

  Future<Product> updateProduct({
    required String productId,
    String? name,
    String? description,
    double? price,
    String? category,
    String? platform,
    List<String>? images,
    String? status,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (description != null) data['description'] = description;
      if (price != null) data['price'] = price;
      if (category != null) data['category'] = category;
      if (platform != null) data['platform'] = platform;
      if (images != null) data['images'] = images;
      if (status != null) data['status'] = status;

      final response = await _httpService.put('/api/trader/products/$productId', data: data);
      final updatedProduct = Product.fromJson(response.data);
      
      // Update local state
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = updatedProduct;
        notifyListeners();
      }
      
      return updatedProduct;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _httpService.delete('/api/trader/products/$productId');
      
      // Remove from local state
      _products.removeWhere((p) => p.id == productId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateProductStatus(String productId, String status) async {
    try {
      await _httpService.patch('/api/trader/products/$productId/status', data: {
        'status': status,
      });
      
      // Update local state
      final index = _products.indexWhere((p) => p.id == productId);
      if (index != -1) {
        _products[index] = Product(
          id: _products[index].id,
          name: _products[index].name,
          description: _products[index].description,
          price: _products[index].price,
          category: _products[index].category,
          platform: _products[index].platform,
          images: _products[index].images,
          status: status,
          currency: _products[index].currency,
          createdAt: _products[index].createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _httpService.put('/api/trader/orders/$orderId/status', data: {
        'status': status,
      });
      
      // Update local state
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = Order(
          id: _orders[index].id,
          orderNumber: _orders[index].orderNumber,
          productName: _orders[index].productName,
          productImage: _orders[index].productImage,
          status: status,
          totalAmount: _orders[index].totalAmount,
          createdAt: _orders[index].createdAt,
          sellerName: _orders[index].sellerName,
          buyerName: _orders[index].buyerName,
          traderProfit: _orders[index].traderProfit,
          items: _orders[index].items,
        );
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  void clearTraderData() {
    _dashboard = null;
    _products.clear();
    _orders.clear();
    _wallet = null;
    notifyListeners();
  }
}
