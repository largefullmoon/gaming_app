import 'ad_model.dart';

class SearchResult {
  final List<Ad> ads;
  final int total;
  final int page;
  final int totalPages;
  final List<String> suggestions;
  final Map<String, int> facets;

  SearchResult({
    required this.ads,
    required this.total,
    required this.page,
    required this.totalPages,
    this.suggestions = const [],
    this.facets = const {},
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    return SearchResult(
      ads: (json['ads'] as List? ?? [])
          .map((item) => Ad.fromJson(item as Map<String, dynamic>))
          .toList(),
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      suggestions: List<String>.from(json['suggestions'] ?? []),
      facets: Map<String, int>.from(json['facets'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ads': ads.map((ad) => ad.toJson()).toList(),
      'total': total,
      'page': page,
      'totalPages': totalPages,
      'suggestions': suggestions,
      'facets': facets,
    };
  }
}
