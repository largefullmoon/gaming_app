import 'http_service.dart';
import '../utils/date_time_parser.dart';

class Review {
  final String id;
  final double rating;
  final String comment;
  final String reviewerId;
  final String reviewerName;
  final String? reviewerAvatar;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.rating,
    required this.comment,
    required this.reviewerId,
    required this.reviewerName,
    this.reviewerAvatar,
    required this.createdAt,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      rating: json['rating'].toDouble(),
      comment: json['comment'] ?? '',
      reviewerId: json['reviewer']['id'],
      reviewerName: json['reviewer']['name'] ?? 'Anonymous',
      reviewerAvatar: json['reviewer']['avatar'],
      createdAt: DateTimeParser.parse(json['created_at']),
    );
  }
}

class ReviewsResponse {
  final List<Review> reviews;
  final double averageRating;
  final int reviewCount;

  ReviewsResponse({
    required this.reviews,
    required this.averageRating,
    required this.reviewCount,
  });

  factory ReviewsResponse.fromJson(Map<String, dynamic> json) {
    return ReviewsResponse(
      reviews: (json['reviews'] as List)
          .map((review) => Review.fromJson(review))
          .toList(),
      averageRating: json['average_rating'].toDouble(),
      reviewCount: json['review_count'],
    );
  }
}

class ReviewService {
  final HttpService _httpService = HttpService();

  Future<ReviewsResponse> getAdReviews(String adId) async {
    try {
      // Backend only exposes ad review listing under this path (web product page uses counts on the ad).
      final response = await _httpService.get('/api/user/mobile/reviews/$adId');

      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return ReviewsResponse.fromJson(response.data as Map<String, dynamic>);
      }
      throw Exception('Failed to fetch reviews');
    } catch (e) {
      throw Exception('Failed to fetch reviews: $e');
    }
  }

  Future<String> addReview(String adId, double rating, String comment) async {
    try {
      final response = await _httpService.post(
        '/api/user/mobile/reviews/$adId',
        data: {
          'rating': rating,
          'comment': comment,
        },
      );

      if (response.statusCode == 201) {
        return response.data['review_id']?.toString() ?? '';
      }
      throw Exception('Failed to add review');
    } catch (e) {
      throw Exception('Failed to add review: $e');
    }
  }

  Future<void> deleteReview(String reviewId) async {
    try {
      final response = await _httpService.delete('/api/user/mobile/reviews/$reviewId');

      if (response.statusCode != 200) {
        throw Exception('Failed to delete review');
      }
    } catch (e) {
      throw Exception('Failed to delete review: $e');
    }
  }
}