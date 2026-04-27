import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class AppBanner {
  final String id;
  final String title;
  final String subtitle;
  final String description;
  final String buttonText;
  final String buttonLink;
  final String image;
  final bool isActive;
  final int priority;

  AppBanner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.buttonText,
    required this.buttonLink,
    required this.image,
    required this.isActive,
    required this.priority,
  });

  factory AppBanner.fromJson(Map<String, dynamic> json) {
    return AppBanner(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      description: json['description'] ?? '',
      buttonText: json['buttonText'] ?? '',
      buttonLink: json['buttonLink'] ?? '',
      image: json['image'] ?? '',
      isActive: json['isActive'] ?? true,
      priority: json['priority'] ?? 1,
    );
  }
}

class BannerService {
  static Future<List<AppBanner>> getBanners() async {
    try {
      final url = Uri.parse('${ApiConfig.BASE_URL}/api/user/banners');
      
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final bannersData = data['banners'] as List;
        
        return bannersData
            .map((banner) => AppBanner.fromJson(banner))
            .where((banner) => banner.isActive)
            .toList();
      } else {
        print('Failed to load banners: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error fetching banners: $e');
      return [];
    }
  }
}