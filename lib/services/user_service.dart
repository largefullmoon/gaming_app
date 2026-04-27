import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/app_models.dart' as AppModels;
import '../models/paginated_response.dart';
import '../config/api_config.dart' hide User;
import 'http_service.dart';

class UserService extends ChangeNotifier {
  static final UserService _instance = UserService._internal();
  factory UserService() => _instance;
  UserService._internal();

  final HttpService _httpService = HttpService();
  
  AppModels.WalletBalance? _wallet;
  List<AppModels.Transaction> _transactions = [];
  List<AppModels.Order> _orders = [];
  List<AppModels.NotificationModel> _notifications = [];
  bool _isLoading = false;

  AppModels.WalletBalance? get wallet => _wallet;
  List<AppModels.Transaction> get transactions => _transactions;
  List<AppModels.Order> get orders => _orders;
  List<AppModels.NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;

  Future<Map<String, dynamic>> getWallet() async {
    try {
      // Wallet summary
      final walletResponse = await _httpService.get('/api/user/wallet');
      final walletJson = walletResponse.data is Map<String, dynamic>
          ? walletResponse.data as Map<String, dynamic>
          : <String, dynamic>{};

      double _asDouble(dynamic v) {
        if (v == null) return 0.0;
        if (v is num) return v.toDouble();
        return double.tryParse(v.toString()) ?? 0.0;
      }

      final available = _asDouble(walletJson['availableBalance'] ?? walletJson['balance']);
      final pending = _asDouble(walletJson['pendingBalance']);
      final currency = (walletJson['currency'] ?? 'SAR').toString();

      _wallet = AppModels.WalletBalance.fromJson({
        'available': available,
        'pending': pending,
        'total': available + pending,
        'currency': currency,
      });

      // Transactions list (separate endpoint in backend)
      final txResponse = await _httpService.get('/api/user/wallet/transactions');
      final txList = (txResponse.data as List?) ?? const [];

      _transactions = txList
          .whereType<Map<String, dynamic>>()
          .map((t) => AppModels.Transaction.fromJson(t))
          .toList();

      // Optional extras (web parity)
      List<Map<String, dynamic>> pendingOrders = [];
      List<Map<String, dynamic>> withdrawalHistory = [];
      try {
        final pendingResp = await _httpService.get('/api/user/wallet/pending-orders');
        pendingOrders = ((pendingResp.data as List?) ?? const [])
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      } catch (_) {
        // ignore
      }
      try {
        final withdrawResp = await _httpService.get('/api/user/wallet/withdrawal-history');
        withdrawalHistory = ((withdrawResp.data as List?) ?? const [])
            .whereType<Map>()
            .map((e) => e.cast<String, dynamic>())
            .toList();
      } catch (_) {
        // ignore
      }
      
      notifyListeners();
      
      return {
        'balance': _wallet,
        'transactions': _transactions,
        'pending_orders': pendingOrders,
        'withdrawal_history': withdrawalHistory,
      };
    } catch (e) {
      print('Error in getWallet: $e');
      rethrow;
    }
  }

  Future<User> getProfile() async {
    try {
      final response = await _httpService.get('/api/user/profile');
      return User.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<PaginatedResponse<AppModels.Order>> getOrders({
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
        '/api/user/orders',
        queryParameters: queryParams,
      );

      // Backend returns a plain list (already paginated by page/limit query params)
      final list = (response.data as List?) ?? const [];
      final orders = list
          .whereType<Map<String, dynamic>>()
          .map((json) => AppModels.Order.fromJson(json))
          .toList();

      final paginatedResponse = PaginatedResponse<AppModels.Order>(
        data: orders,
        total: orders.length,
        page: page,
        totalPages: 1,
        hasNextPage: orders.length == limit,
        hasPrevPage: page > 1,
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

  Future<PaginatedResponse<AppModels.NotificationModel>> getNotifications({
    int page = 1,
    int limit = ApiConfig.DEFAULT_PAGE_SIZE,
  }) async {
    try {
      final skip = (page - 1) * limit;
      final response = await _httpService.get(
        '/api/user/notifications',
        queryParameters: {
          'limit': limit,
          'skip': skip,
        },
      );

      final list = (response.data as List?) ?? const [];
      final notifications = list
          .whereType<Map<String, dynamic>>()
          .map((n) {
            // Backend uses `notification_type`, app model expects `type`
            if (!n.containsKey('type') && n.containsKey('notification_type')) {
              return AppModels.NotificationModel.fromJson({
                ...n,
                'type': n['notification_type'],
              });
            }
            return AppModels.NotificationModel.fromJson(n);
          })
          .toList();

      final paginatedResponse = PaginatedResponse<AppModels.NotificationModel>(
        data: notifications,
        total: notifications.length,
        page: page,
        totalPages: 1,
        hasNextPage: notifications.length == limit,
        hasPrevPage: page > 1,
      );

      if (page == 1) {
        _notifications = paginatedResponse.data;
      } else {
        _notifications.addAll(paginatedResponse.data);
      }
      
      notifyListeners();
      return paginatedResponse;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _httpService.put('/api/user/notifications/$notificationId/read');
      
      // Update local state
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = AppModels.NotificationModel(
          id: _notifications[index].id,
          title: _notifications[index].title,
          message: _notifications[index].message,
          type: _notifications[index].type,
          isRead: true,
          createdAt: _notifications[index].createdAt,
          data: _notifications[index].data,
        );
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> markAllNotificationsAsRead() async {
    try {
      await _httpService.put('/api/user/notifications/read-all');
      
      // Update local state
      _notifications = _notifications.map((n) => AppModels.NotificationModel(
        id: n.id,
        title: n.title,
        message: n.message,
        type: n.type,
        isRead: true,
        createdAt: n.createdAt,
        data: n.data,
      )).toList();
      
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<AppModels.Order> createOrder({
    required String adId,
    required String sellerId,
    int quantity = 1,
  }) async {
    try {
      // This app uses a cart-based order flow (pending cart orders -> /orders).
      // Keep this method for compatibility but route it through the cart flow.
      throw UnsupportedError(
        'Direct order creation is not supported. Add to cart then call /api/user/orders or /api/user/checkout.',
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> cancelOrder(String orderId) async {
    try {
      await _httpService.post('/api/user/orders/$orderId/cancel');
      
      // Update local state
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        _orders[index] = AppModels.Order(
          id: _orders[index].id,
          orderNumber: _orders[index].orderNumber,
          productName: _orders[index].productName,
          productImage: _orders[index].productImage,
          status: 'cancelled',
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

  /// [accountInfo] must match web/backend: bank_name, account_holder_name, account_number, iban, swift_code, optional notes.
  Future<void> requestWithdrawal({
    required double amount,
    required Map<String, dynamic> accountInfo,
    String? description,
  }) async {
    try {
      await _httpService.post('/api/user/wallet/withdraw', data: {
        'amount': amount,
        'account_info': accountInfo,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
      });
      
      // Optionally refresh wallet data after withdrawal request
      await getWallet();
    } catch (e) {
      rethrow;
    }
  }

  /// Web-version parity: create wallet deposit session (Moyasar)
  /// Backend: POST `/api/user/wallet/deposit`
  Future<Map<String, dynamic>> createWalletDepositSession({
    required double amount,
    String? description,
  }) async {
    final response = await _httpService.post('/api/user/wallet/deposit', data: {
      'amount': amount,
      if (description != null && description.trim().isNotEmpty)
        'description': description.trim(),
    });
    final data = response.data;
    return data is Map<String, dynamic> ? data : <String, dynamic>{};
  }

  /// Web-version parity: process deposit callback after Moyasar payment.
  /// Endpoint redirects to web; we prevent redirect following.
  Future<void> processWalletDepositCallback({
    required String sessionId,
    required String paymentId,
    String status = 'paid',
  }) async {
    final client = http.Client();
    try {
      final uri = Uri.parse('${ApiConfig.API_BASE_URL}/user/wallet/payment/callback').replace(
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
      if (code != 200 && code != 302) {
        final body = await streamed.stream.bytesToString();
        throw Exception('Deposit callback failed ($code): $body');
      }
    } finally {
      client.close();
    }
  }

  Future<Map<String, dynamic>> getSellerProfile(String sellerId) async {
    try {
      // Web parity: scan public `GET /api/ads/home` (no JWT) + merge `GET /api/user/ads` when logged in.
      final Map<String, Map<String, dynamic>> adsById = {};

      try {
        int currentPage = 1;
        int totalPages = 1;
        const batchLimit = 100;

        while (currentPage <= totalPages && currentPage <= 40) {
          final allResponse = await _httpService.get(
            '/api/ads/home',
            queryParameters: {
              'page': currentPage,
              'limit': batchLimit,
            },
          );
          final allData = allResponse.data is Map<String, dynamic>
              ? allResponse.data as Map<String, dynamic>
              : <String, dynamic>{};

          final pag = allData['pagination'];
          if (pag is Map) {
            totalPages = (pag['pages'] as num?)?.toInt() ?? 1;
          }

          final batch = ((allData['ads'] as List?) ?? const [])
              .whereType<Map>()
              .map((e) => e.cast<String, dynamic>())
              .toList();

          if (batch.isEmpty) break;

          for (final ad in batch) {
            final id = (ad['_id'] ?? ad['id'])?.toString();
            if (id != null && id.isNotEmpty) {
              adsById[id] = ad;
            }
          }

          currentPage++;
        }
      } catch (e) {
        if (kDebugMode) {
          print('getSellerProfile: /api/ads/home failed: $e');
        }
      }

      try {
        final mineResponse = await _httpService.get('/api/user/ads');
        for (final raw in ((mineResponse.data as List?) ?? const [])) {
          if (raw is! Map) continue;
          final ad = raw.cast<String, dynamic>();
          final id = (ad['_id'] ?? ad['id'])?.toString();
          if (id != null && id.isNotEmpty) {
            adsById[id] = ad;
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('getSellerProfile: /ads (mine) failed: $e');
        }
      }

      final adsList = adsById.values.toList();
      
      // Find all ads from this specific seller
      List<Map<String, dynamic>> sellerAds = [];
      Map<String, dynamic> bestSellerInfo = {};
      
      for (var ad in adsList) {
        bool isFromSeller = false;
        
        // Check multiple possible seller ID fields
        if (ad['seller_id'] == sellerId || 
            ad['sellerId'] == sellerId ||
            ad['user_id'] == sellerId ||
            (ad['seller'] != null && ad['seller']['id'] == sellerId) ||
            (ad['seller'] != null && ad['seller']['_id'] == sellerId)) {
          isFromSeller = true;
        }
        
        if (isFromSeller) {
          sellerAds.add(ad);
          
          // Extract the most complete seller information available
          if (ad['seller'] != null) {
            final seller = ad['seller'] as Map<String, dynamic>;
            
            // Use the most complete data available
            if (seller['name'] != null && seller['name'].toString().isNotEmpty) {
              bestSellerInfo['name'] = seller['name'];
            }
            if (seller['description'] != null && seller['description'].toString().isNotEmpty) {
              bestSellerInfo['description'] = seller['description'];
            }
            if (seller['verified'] != null) {
              bestSellerInfo['verified'] = seller['verified'];
            }
            if (seller['rating'] != null) {
              bestSellerInfo['rating'] = seller['rating'];
            }
            if (seller['avatar'] != null && seller['avatar'].toString().isNotEmpty) {
              bestSellerInfo['avatar'] = seller['avatar'];
            }
            if (seller['location'] != null && seller['location'].toString().isNotEmpty) {
              bestSellerInfo['location'] = seller['location'];
            }
          }
          
          // Also collect data from ad-level fields as backup
          bestSellerInfo['name'] = bestSellerInfo['name'] ?? ad['seller_name'];
          bestSellerInfo['verified'] = bestSellerInfo['verified'] ?? ad['seller_verified'];
          bestSellerInfo['location'] = bestSellerInfo['location'] ?? ad['location'];
        }
      }
      
      // If we found seller ads, calculate comprehensive seller profile
      if (sellerAds.isNotEmpty) {
        // Calculate average rating from seller's ads
        double avgRating = 4.0; // Default
        final adRatings = sellerAds
            .where((ad) => ad['rating'] != null)
            .map((ad) => (ad['rating'] as num).toDouble())
            .toList();
        
        if (adRatings.isNotEmpty) {
          avgRating = adRatings.reduce((a, b) => a + b) / adRatings.length;
        }
        
        // Use seller rating if available, otherwise use calculated average
        final finalRating = bestSellerInfo['rating'] != null 
            ? (bestSellerInfo['rating'] as num).toDouble() 
            : avgRating;
        
        return {
          'id': sellerId,
          'name': bestSellerInfo['name'] ?? 'Store Owner',
          'description': bestSellerInfo['description'] ?? 'Professional seller offering quality products',
          'rating': finalRating,
          'verified': bestSellerInfo['verified'] ?? false,
          'location': bestSellerInfo['location'] ?? 'Saudi Arabia',
          'avatar': bestSellerInfo['avatar'],
          'totalAds': sellerAds.length,
        };
      }
      
      // If all strategies fail, throw exception to be handled by caller
      throw Exception('No seller data found for ID: $sellerId');
      
    } catch (e) {
      print('Error fetching seller profile: $e');
      // Re-throw the error so the GameStore can handle it appropriately
      throw Exception('Could not fetch seller profile from backend: $e');
    }
  }

  void clearUserData() {
    _wallet = null;
    _transactions.clear();
    _orders.clear();
    _notifications.clear();
    notifyListeners();
  }
}
