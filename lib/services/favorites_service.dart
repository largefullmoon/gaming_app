import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'http_service.dart';
import '../models/ad_model.dart';

class FavoritesService extends ChangeNotifier {
  static final FavoritesService _instance = FavoritesService._internal();
  factory FavoritesService() => _instance;
  FavoritesService._internal();

  final HttpService _httpService = HttpService();
  Set<String> _favoriteIds = <String>{};
  List<Ad> _favoriteAds = [];
  bool _isLoading = false;
  static const String _favoritesKey = 'favorite_ads';

  Set<String> get favoriteIds => _favoriteIds;
  List<Ad> get favoriteAds => _favoriteAds;
  bool get isLoading => _isLoading;

  Future<void> loadFavorites() async {
    try {
      _isLoading = true;
      notifyListeners();

      debugPrint('FavoritesService: Starting to load favorites...');

      // Try to fetch from API first
      final response = await _httpService.get('/api/user/favorites');
      
      debugPrint('FavoritesService: API response received: ${response.data}');
      
      // The API returns the ads directly as an array, not wrapped in a data property
      if (response.data is List) {
        final favoritesList = response.data as List;
        debugPrint('FavoritesService: Processing ${favoritesList.length} favorites from API');
        
        _favoriteAds = favoritesList
            .map((item) {
              try {
                return Ad.fromJson(item);
              } catch (e) {
                debugPrint('FavoritesService: Error parsing ad: $e, data: $item');
                return null;
              }
            })
            .where((ad) => ad != null)
            .cast<Ad>()
            .toList();
        
        _favoriteIds = _favoriteAds.map((ad) => ad.id).toSet();
        
        // Save to local storage as backup
        await _saveFavoritesToLocal();
        
        debugPrint('FavoritesService: Loaded ${_favoriteAds.length} favorites from API');
        debugPrint('FavoritesService: Favorite IDs: $_favoriteIds');
      } else {
        debugPrint('FavoritesService: API response is not a list: ${response.data}');
        // Fallback to local storage
        await _loadFavoritesFromLocal();
      }
    } catch (e) {
      debugPrint('FavoritesService: Error loading favorites from API: $e');
      // Fallback to local storage
      await _loadFavoritesFromLocal();
    } finally {
      _isLoading = false;
      notifyListeners();
      debugPrint('FavoritesService: Finished loading favorites. Total: ${_favoriteAds.length}');
    }
  }

  Future<void> _loadFavoritesFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesList = prefs.getStringList(_favoritesKey) ?? [];
      _favoriteIds = favoritesList.toSet();
    } catch (e) {
      debugPrint('Error loading favorites from local storage: $e');
    }
  }

  Future<void> _saveFavoritesToLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_favoritesKey, _favoriteIds.toList());
    } catch (e) {
      debugPrint('Error saving favorites to local storage: $e');
    }
  }

  bool isFavorite(String adId) {
    return _favoriteIds.contains(adId);
  }

  Future<void> toggleFavorite(String adId) async {
    try {
      // Optimistically update the UI
      final wasInFavorites = _favoriteIds.contains(adId);
      
      if (wasInFavorites) {
        _favoriteIds.remove(adId);
        _favoriteAds.removeWhere((ad) => ad.id == adId);
      } else {
        _favoriteIds.add(adId);
      }
      
      notifyListeners();

      // Web parity: POST /api/ads/:id/favorite
      await _httpService.post('/api/ads/$adId/favorite');
      
      // Update local storage
      await _saveFavoritesToLocal();
      
      // If we added to favorites and don't have the full ad data, fetch it
      if (!wasInFavorites && !_favoriteAds.any((ad) => ad.id == adId)) {
        try {
          final adResponse = await _httpService.get('/api/ads/$adId');
          final raw = adResponse.data;
          final map = raw is Map<String, dynamic>
              ? raw
              : <String, dynamic>{};
          final adJson = map['ad'] is Map
              ? Map<String, dynamic>.from(map['ad'] as Map)
              : map;
          final ad = Ad.fromJson(adJson);
          _favoriteAds.add(ad);
          notifyListeners();
        } catch (e) {
          debugPrint('Error fetching ad details: $e');
        }
      }
      
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      
      // Revert optimistic update on error
      if (_favoriteIds.contains(adId)) {
        _favoriteIds.remove(adId);
        _favoriteAds.removeWhere((ad) => ad.id == adId);
      } else {
        _favoriteIds.add(adId);
      }
      notifyListeners();
      rethrow;
    }
  }

  Future<void> addToFavorites(String adId) async {
    if (!_favoriteIds.contains(adId)) {
      await toggleFavorite(adId);
    }
  }

  Future<void> removeFromFavorites(String adId) async {
    if (_favoriteIds.contains(adId)) {
      await toggleFavorite(adId);
    }
  }

  Future<void> clearAllFavorites() async {
    try {
      // Note: This would require a backend endpoint to clear all favorites
      // For now, we'll clear locally
      _favoriteIds.clear();
      _favoriteAds.clear();
      await _saveFavoritesToLocal();
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing favorites: $e');
    }
  }

  int get favoritesCount => _favoriteIds.length;
}
