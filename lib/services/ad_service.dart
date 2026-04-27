import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'dart:convert';
import '../models/ad_model.dart' hide PaginatedResponse, Category, Platform;
import '../models/paginated_response.dart';
import '../models/category_model.dart' as CategoryModel;
import '../models/platform_model.dart' as PlatformModel;
import '../config/api_config.dart';
import 'http_service.dart';

class AdService extends ChangeNotifier {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  final HttpService _httpService = HttpService();
  
  List<Ad> _ads = [];
  List<CategoryModel.Category> _categories = [];
  List<PlatformModel.Platform> _platforms = [];
  bool _isLoading = false;

  List<Ad> get ads => _ads;
  List<CategoryModel.Category> get categories => _categories;
  List<PlatformModel.Platform> get platforms => _platforms;
  bool get isLoading => _isLoading;

  /// Web `GET /api/ads/:id` returns `{ ad: { ... } }`; some routes return the document directly.
  Map<String, dynamic> _unwrapAdPayload(dynamic data) {
    if (data is Map<String, dynamic>) {
      final ad = data['ad'];
      if (ad is Map<String, dynamic>) {
        return ad;
      }
      if (ad is Map) {
        return Map<String, dynamic>.from(ad);
      }
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return <String, dynamic>{};
  }

  PaginatedResponse<Ad> _parseAdsHomeResponse(
    dynamic raw,
    int fallbackPage,
  ) {
    final responseData = raw is Map<String, dynamic>
        ? raw
        : <String, dynamic>{};

    final adsList = (responseData['ads'] as List?)
            ?.whereType<Map>()
            .map((item) => Ad.fromJson(item.cast<String, dynamic>()))
            .toList() ??
        [];

    final total = (responseData['total'] as num?)?.toInt() ?? adsList.length;
    final pag = responseData['pagination'];
    int respPage = fallbackPage;
    int totalPages = 1;
    if (pag is Map) {
      respPage = (pag['page'] as num?)?.toInt() ?? fallbackPage;
      totalPages = (pag['pages'] as num?)?.toInt() ?? 1;
    }
    final hasNextPage = respPage < totalPages;
    final hasPrevPage = respPage > 1;

    return PaginatedResponse<Ad>(
      data: adsList,
      total: total,
      page: respPage,
      totalPages: totalPages,
      hasNextPage: hasNextPage,
      hasPrevPage: hasPrevPage,
    );
  }

  Future<PaginatedResponse<Ad>> getAds({
    int page = 1,
    int limit = 20, // Increased default from 10 to 20 for mobile
    String? category,
    String? platform,
    String? search,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'page': page,
        'limit': limit,
      };
      
      if (category != null) queryParams['category'] = category;
      if (platform != null) queryParams['platform'] = platform;
      if (search != null && search.isNotEmpty) queryParams['search'] = search;

      // Web parity: public home feed (works with or without JWT).
      // Backend: GET /api/ads/home
      final response = await _httpService.get(
        '/api/ads/home',
        queryParameters: queryParams,
      );

      final paginatedResponse =
          _parseAdsHomeResponse(response.data, page);

      // One request == one page of results (used by home pagination and callers that pass `page`).
      _ads = paginatedResponse.data;
      
      notifyListeners();
      return paginatedResponse;
    } catch (e) {
      rethrow;
    }
  }

  Future<Ad> getAdDetails(String adId) async {
    try {
      // Web parity: GET /api/ads/:id
      final response = await _httpService.get('/api/ads/$adId');
      final ad = Ad.fromJson(_unwrapAdPayload(response.data));
      
      // Update local cache if the ad exists in our list
      final index = _ads.indexWhere((item) => item.id == adId);
      if (index != -1) {
        _ads[index] = ad;
        notifyListeners();
      }
      
      return ad;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Ad>> getUserAds() async {
    try {
      final response = await _httpService.get('/api/user/ads');
      
      if (response.data is List) {
        return (response.data as List)
            .map((item) => Ad.fromJson(item))
            .toList();
      } else {
        return [];
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deleteAd(String adId) async {
    try {
      await _httpService.delete('/api/user/ads/$adId');
      // Remove from local cache if exists
      _ads.removeWhere((ad) => ad.id == adId);
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<List<String>> getCities() async {
    try {
      final response = await _httpService.get('/api/user/cities');
      if (response.data['cities'] is List) {
        return (response.data['cities'] as List).cast<String>();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<double> getShippingCost(String city) async {
    try {
      final response = await _httpService.get('/api/user/shipping-cost/$city');
      return (response.data['shipping_cost'] as num).toDouble();
    } catch (e) {
      return 20.0; // Default shipping cost
    }
  }

  Future<SearchResult> searchAds({
    required String query,
    String? category,
    String? platform,
    double? minPrice,
    double? maxPrice,
    int page = 1,
    int limit = ApiConfig.DEFAULT_PAGE_SIZE,
  }) async {
    try {
      // Web parity: same public listing as home (`GET /api/ads/home`) with text search.
      final queryParams = <String, dynamic>{
        'search': query,
        'page': page,
        'limit': limit,
      };
      
      if (category != null) queryParams['category'] = category;
      if (platform != null) queryParams['platform'] = platform;
      if (minPrice != null) queryParams['priceMin'] = minPrice;
      if (maxPrice != null) queryParams['priceMax'] = maxPrice;

      final response = await _httpService.get(
        '/api/ads/home',
        queryParameters: queryParams,
      );

      final parsed = _parseAdsHomeResponse(response.data, page);

      final searchResult = SearchResult(
        query: query,
        results: parsed.data,
        pagination: Pagination(
          page: parsed.page,
          limit: limit,
          total: parsed.total,
          pages: parsed.totalPages,
        ),
      );
      
      // Update the internal ads list with search results
      _ads = searchResult.results;
      
      notifyListeners();
      return searchResult;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<CategoryModel.Category>> getCategories() async {
    try {
      // Backend does NOT expose /api/categories/mobile.
      // Calling that hits /api/categories/<id> with id="mobile" and causes ObjectId errors.
      final response = await _httpService.get('/api/categories');
      // Backend returns the categories array directly
      final categoriesData = response.data is List ? response.data : (response.data['categories'] ?? []);
      _categories = (categoriesData as List)
          .map((item) => CategoryModel.Category.fromJson(item))
          .toList();
      
      notifyListeners();
      return _categories;
    } catch (e) {
      print('Error loading categories: $e');
      rethrow;
    }
  }

  Future<List<PlatformModel.Platform>> getPlatforms() async {
    try {
      // Backend does NOT expose /api/platforms/mobile.
      // Calling that hits /api/platforms/<id> with id="mobile" and causes ObjectId errors.
      final response = await _httpService.get('/api/platforms');
      // Backend returns the platforms array directly
      final platformsData = response.data is List ? response.data : (response.data['platforms'] ?? []);
      _platforms = (platformsData as List)
          .map((item) => PlatformModel.Platform.fromJson(item))
          .toList();
      
      notifyListeners();
      return _platforms;
    } catch (e) {
      print('Error loading platforms: $e');
      rethrow;
    }
  }

  Future<void> toggleFavorite(String adId) async {
    try {
      // Web parity: POST /api/ads/:id/favorite
      final response = await _httpService.post('/api/ads/$adId/favorite');
      final isFavorite = response.data is Map ? response.data['isFavorite'] : null;
      
      // Update local state
      final index = _ads.indexWhere((ad) => ad.id == adId);
      if (index != -1) {
        final bool nextIsFavorited = isFavorite is bool
            ? isFavorite
            : !(_ads[index].isFavorited ?? false);
        final updatedAd = Ad.fromJson({
          ..._ads[index].toJson(),
          'is_favorited': nextIsFavorited,
        });
        _ads[index] = updatedAd;
        notifyListeners();
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<PaginatedResponse<Ad>> getFavorites({
    int page = 1,
    int limit = ApiConfig.DEFAULT_PAGE_SIZE,
  }) async {
    try {
      // Backend returns favorites as a plain list of ads
      final response = await _httpService.get('/api/user/favorites');
      final list = (response.data as List?) ?? const [];
      final ads = list
          .whereType<Map>()
          .map((e) => Ad.fromJson(e.cast<String, dynamic>()))
          .toList();

      // Client-side pagination fallback (backend currently returns the full list)
      final start = (page - 1) * limit;
      final end = (start + limit) > ads.length ? ads.length : (start + limit);
      final pageItems = (start >= ads.length) ? <Ad>[] : ads.sublist(start, end);

      return PaginatedResponse<Ad>(
        data: pageItems,
        total: ads.length,
        page: page,
        totalPages: (ads.length + limit - 1) ~/ limit,
        hasNextPage: end < ads.length,
        hasPrevPage: page > 1,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<Ad> createAd({
    required String title,
    required String description,
    required double price,
    required String category,
    required String platform,
    required List<String> images,
    String currency = 'SAR',
  }) async {
    try {
      final response = await _httpService.post('/api/trader/products', data: {
        'name': title,
        'description': description,
        'price': price,
        'category': category,
        'platform': platform,
        'images': images,
        'currency': currency,
      });

      return Ad.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Ad> createUserAd({
    required String title,
    required String description,
    required double price,
    required String category,
    required String platform,
    required List<String> images,
    String? location,
    String? condition,
    String? type,
    int? quantity,
    List<String>? features,
    String currency = 'SAR',
  }) async {
    try {
      final response = await _httpService.post('/api/user/ads', data: {
        'title': title,
        'description': description,
        'price': price,
        'currency': currency,
        'category': category,
        'platform': platform,
        'images': images,
        'location': location ?? 'Riyadh, Saudi Arabia',
        'condition': condition ?? 'New',
        'type': type ?? 'Pickup',
        'quantity': quantity ?? 1,
        'inStock': true,
        'availability': 'In Stock',
        'features': features ?? [],
      });

      return Ad.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  /// Web-version parity: create user ad using multipart/form-data (real files).
  /// Backend: POST /api/user/ads (multipart) with repeated `images` parts.
  Future<Ad> createUserAdMultipart({
    required String title,
    required String description,
    required double price,
    required String category,
    required String platform,
    required List<XFile> images,
    String? location,
    String? condition,
    String? type,
    int? quantity,
    List<String>? features,
    String currency = 'SAR',
  }) async {
    try {
      if (images.isEmpty) {
        throw Exception('Please add at least one image');
      }

      final form = FormData.fromMap({
        'title': title,
        'description': description,
        'price': price,
        'currency': currency,
        'category': category,
        'platform': platform,
        'location': location ?? 'Riyadh, Saudi Arabia',
        'condition': condition ?? 'New',
        'type': type ?? 'Pickup',
        'quantity': quantity ?? 1,
        'inStock': true,
        'availability': 'In Stock',
        // Backend expects JSON string for list in multipart.
        'features': jsonEncode(features ?? const []),
      });

      for (int i = 0; i < images.length; i++) {
        final x = images[i];
        final bytes = await x.readAsBytes();
        final filename = (x.name.isNotEmpty)
            ? x.name
            : (x.path.isNotEmpty
                ? x.path.split('/').last.split('\\').last
                : 'image_$i.jpg');

        form.files.add(
          MapEntry(
            // IMPORTANT: Backend iterates request.files by key and reads request.files[key],
            // so repeated keys would only keep the first file. Send unique keys.
            'images_$i',
            MultipartFile.fromBytes(bytes, filename: filename),
          ),
        );
      }

      final response = await _httpService.post(
        '/api/user/ads',
        data: form,
        options: Options(contentType: 'multipart/form-data'),
      );

      return Ad.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Ad> updateAd({
    required String adId,
    String? title,
    String? description,
    double? price,
    String? category,
    String? platform,
    List<String>? images,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (title != null) data['title'] = title;
      if (description != null) data['description'] = description;
      if (price != null) data['price'] = price;
      if (category != null) data['category'] = category;
      if (platform != null) data['platform'] = platform;
      if (images != null) data['images'] = images;

      // Web parity: PUT /api/user/ads/:id (response is `{ msg }` only)
      await _httpService.put('/api/user/ads/$adId', data: data);
      return getAdDetails(adId);
    } catch (e) {
      rethrow;
    }
  }

  Future<PaginatedResponse<Ad>> getAdsBySeller({
    required String sellerId,
    int page = 1,
    int limit = ApiConfig.DEFAULT_PAGE_SIZE,
    String? category,
    String? platform,
  }) async {
    try {
      // Web parity: scan public `/api/ads/home` pages and filter by seller (no JWT required).
      final List<Map<String, dynamic>> allAds = [];
      int currentPage = 1;
      int totalPages = 1;
      const batchLimit = 100;

      while (currentPage <= totalPages && currentPage <= 40) {
        final queryParams = <String, dynamic>{
          'page': currentPage,
          'limit': batchLimit,
        };

        if (category != null) queryParams['category'] = category;
        if (platform != null) queryParams['platform'] = platform;

        final response = await _httpService.get(
          '/api/ads/home',
          queryParameters: queryParams,
        );

        final responseData = response.data is Map<String, dynamic>
            ? response.data as Map<String, dynamic>
            : <String, dynamic>{};

        final pag = responseData['pagination'];
        if (pag is Map) {
          totalPages = (pag['pages'] as num?)?.toInt() ?? 1;
        }

        final batch = (responseData['ads'] as List?)
                ?.whereType<Map>()
                .map((e) => e.cast<String, dynamic>())
                .toList() ??
            [];

        if (batch.isEmpty) break;

        allAds.addAll(batch);
        currentPage++;
      }

      String? sellerIdFrom(Map<String, dynamic> ad) {
        final direct =
            ad['seller_id']?.toString() ?? ad['sellerId']?.toString();
        if (direct != null && direct.trim().isNotEmpty) return direct.trim();
        final userId = ad['user_id']?.toString();
        if (userId != null && userId.trim().isNotEmpty) return userId.trim();
        final seller = ad['seller'];
        if (seller is Map) {
          final sid = seller['id']?.toString() ?? seller['_id']?.toString();
          if (sid != null && sid.trim().isNotEmpty) return sid.trim();
        }
        return null;
      }

      final sellerAds = allAds
          .where((ad) => sellerIdFrom(ad) == sellerId)
          .map((ad) => Ad.fromJson(ad))
          .toList();

      // Client-side pagination
      final start = (page - 1) * limit;
      final end = (start + limit) > sellerAds.length
          ? sellerAds.length
          : (start + limit);
      final pageItems =
          (start >= sellerAds.length) ? <Ad>[] : sellerAds.sublist(start, end);

      return PaginatedResponse<Ad>(
        data: pageItems,
        total: sellerAds.length,
        page: page,
        totalPages: (sellerAds.length + limit - 1) ~/ limit,
        hasNextPage: end < sellerAds.length,
        hasPrevPage: page > 1,
      );
    } catch (e) {
      print('Error in getAdsBySeller: $e');
      rethrow;
    }
  }

  void clearAds() {
    _ads.clear();
    notifyListeners();
  }
}