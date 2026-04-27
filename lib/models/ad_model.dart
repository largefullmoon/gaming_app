import '../utils/date_time_parser.dart';
import '../utils/image_utils.dart';

class Ad {
  final String id;
  final String title;
  final String description;
  final double price;
  final String currency;
  final String category;
  final String platform;
  final String? categoryName;  // Added for display purposes
  final String? platformName;  // Added for display purposes
  final Map<String, dynamic>? categoryObj;  // Full category object with icon
  final Map<String, dynamic>? platformObj;  // Full platform object with icon
  final String? sellerName;
  final bool? sellerVerified;
  final List<String> images;
  final DateTime createdAt;
  final bool? isFavorited;
  final Seller? seller;
  final String? status;
  final String? location;
  final String? sellerId; // Added for chat functionality
  final double? rating;
  final int? reviewCount;

  Ad({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.currency,
    required this.category,
    required this.platform,
    this.categoryName,
    this.platformName,
    this.categoryObj,
    this.platformObj,
    this.sellerName,
    this.sellerVerified,
    required this.images,
    required this.createdAt,
    this.isFavorited,
    this.seller,
    this.status,
    this.location,
    this.sellerId,
    this.rating,
    this.reviewCount,
  });

  factory Ad.fromJson(Map<String, dynamic> json) {
    String _stringFromDynamic(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      return value.toString();
    }

    String _nameFromMaybeObject(dynamic value) {
      if (value == null) return '';
      if (value is String) return value;
      if (value is Map) {
        final name = value['name'];
        if (name is String) return name;
        if (name != null) return name.toString();
      }
      return value.toString();
    }

    return Ad(
      id: json['id'] ?? json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'SAR',
      category: _nameFromMaybeObject(json['category']),
      platform: _nameFromMaybeObject(json['platform']),
      categoryName: json['category_name'] ?? json['categoryName'],
      platformName: json['platform_name'] ?? json['platformName'],
      categoryObj: json['category'] is Map ? Map<String, dynamic>.from(json['category']) : null,
      platformObj: json['platform'] is Map ? Map<String, dynamic>.from(json['platform']) : null,
      sellerName: json['seller_name'] ?? json['sellerName'] ?? json['storeName'],
      sellerVerified: json['seller_verified'] ?? json['sellerVerified'] ?? json['verified'],
      images: _mergeAdImageUrls(json),
      createdAt: DateTimeParser.parse(json['created_at']),
      isFavorited: json['is_favorited'],
      seller: json['seller'] != null ? Seller.fromJson(json['seller']) : null,
      status: json['status'],
      location: json['location'],
      sellerId: _stringFromDynamic(json['sellerId'] ?? json['user_id'] ?? json['seller_id']),
      rating: json['rating']?.toDouble(),
      reviewCount: json['review_count']?.toInt(),
    );
  }

  /// Combines `images` and primary `image` from API, normalizes paths to full URLs, dedupes.
  static List<String> _mergeAdImageUrls(Map<String, dynamic> json) {
    final seen = <String>{};
    final out = <String>[];

    void tryAdd(String? raw) {
      final s = raw?.toString().trim() ?? '';
      if (s.isEmpty) return;
      final u = ImageUtils.normalizeImagePath(s);
      if (u.isEmpty || seen.contains(u)) return;
      seen.add(u);
      out.add(u);
    }

    final imgs = json['images'];
    if (imgs is List) {
      for (final e in imgs) {
        tryAdd(e?.toString());
      }
    }
    final primary = json['image']?.toString().trim();
    if (primary != null && primary.isNotEmpty) {
      final u = ImageUtils.normalizeImagePath(primary);
      if (u.isNotEmpty && !seen.contains(u)) {
        out.insert(0, u);
        seen.add(u);
      }
    }
    return out;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'currency': currency,
      'category': category,
      'platform': platform,
      'category_name': categoryName,
      'platform_name': platformName,
      'seller_name': sellerName,
      'seller_verified': sellerVerified,
      'images': images,
      'created_at': createdAt.toIso8601String(),
      'is_favorited': isFavorited,
      'seller': seller?.toJson(),
      'status': status,
      'location': location,
      'sellerId': sellerId,
      'rating': rating,
      'review_count': reviewCount,
    };
  }
}

class Seller {
  final String id;
  final String name;
  final bool verified;
  final double? rating;

  Seller({
    required this.id,
    required this.name,
    required this.verified,
    this.rating,
  });

  factory Seller.fromJson(Map<String, dynamic> json) {
    return Seller(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      verified: json['verified'] ?? false,
      rating: json['rating']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'verified': verified,
      'rating': rating,
    };
  }
}

class PaginatedResponse<T> {
  final List<T> data;
  final Pagination pagination;

  PaginatedResponse({
    required this.data,
    required this.pagination,
  });

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJsonT,
    String dataKey,
  ) {
    return PaginatedResponse(
      data: (json[dataKey] as List?)
          ?.map((item) => fromJsonT(item))
          .toList() ?? [],
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }
}

class Pagination {
  final int page;
  final int limit;
  final int total;
  final int pages;

  Pagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 20,
      total: json['total'] ?? 0,
      pages: json['pages'] ?? 1,
    );
  }

  bool get hasNextPage => page < pages;
  bool get hasPreviousPage => page > 1;
}

class Category {
  final String id;
  final String name;
  final String? icon;

  Category({
    required this.id,
    required this.name,
    this.icon,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      icon: json['icon'],
    );
  }
}

class Platform {
  final String id;
  final String name;
  final String? icon;

  Platform({
    required this.id,
    required this.name,
    this.icon,
  });

  factory Platform.fromJson(Map<String, dynamic> json) {
    return Platform(
      id: json['id'] ?? json['_id'] ?? '',
      name: json['name'] ?? '',
      icon: json['icon'],
    );
  }
}

class SearchResult {
  final String query;
  final List<Ad> results;
  final Pagination pagination;

  SearchResult({
    required this.query,
    required this.results,
    required this.pagination,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      query: json['query'] ?? '',
      results: (json['results'] as List?)
          ?.map((item) => Ad.fromJson(item))
          .toList() ?? [],
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }
}