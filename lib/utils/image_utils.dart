import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/api_config.dart';

class ImageUtils {
  /// Normalize backend image paths (e.g. `ads/x.jpg`, `uploads/ads/x.jpg`, `/uploads/ads/x.jpg`)
  /// into full URLs so UI can render them correctly.
  static String normalizeImagePath(String imagePath) {
    var p = imagePath.trim();
    if (p.isEmpty) return '';

    // Normalize path separators for URLs coming from Windows-style paths.
    p = p.replaceAll('\\', '/');

    // Handle scheme-less URLs
    if (p.startsWith('//')) {
      return 'https:$p';
    }

    // Already a full URL
    if (p.startsWith('http://') || p.startsWith('https://')) {
      final lower = p.toLowerCase();
      // Some Android builds block cleartext HTTP. Upgrade known hosts to HTTPS.
      const hostsToForceHttps = [
        'api.userg.sa',
        'mobile.developzone.tech',
        'developzone.tech',
      ];

      final isHttp = lower.startsWith('http://');
      if (isHttp && hostsToForceHttps.any((h) => lower.contains(h))) {
        return 'https://${p.substring('http://'.length)}';
      }

      return p;
    }

    final lower = p.toLowerCase();

    // Sometimes a host is stored without a scheme
    if (lower.contains('api.userg.sa') && !lower.startsWith('http')) {
      return 'https://$p';
    }

    // Flutter assets
    if (p.startsWith('assets/')) return p;

    // Only treat leading `/` as server-path if it looks like uploads/ads.
    if (p.startsWith('/')) {
      if (p.startsWith('/uploads/') || p.contains('/uploads/') || p.contains('/ads/')) {
        return '${ApiConfig.BASE_URL}$p';
      }
      // Unknown absolute path (could be local file path in some contexts) - return as-is.
      return p;
    }

    // Backend uses these storage shapes frequently (case-insensitive)
    if (lower.startsWith('uploads/')) {
      final rest = p.substring(p.indexOf('/') + 1); // drop "uploads/"
      return '${ApiConfig.BASE_URL}/uploads/$rest';
    }
    if (lower.startsWith('ads/')) {
      final rest = p.substring(p.indexOf('/') + 1); // drop "ads/"
      return '${ApiConfig.BASE_URL}/uploads/ads/$rest';
    }

    // Handle `uploads/ads/...` already covered above; here we cover `something/ads/...`
    if (lower.contains('ads/')) {
      // If it already contains uploads/, keep it. Otherwise assume under /uploads/.
      if (lower.startsWith('uploads/')) return '${ApiConfig.BASE_URL}/$p';
      return '${ApiConfig.BASE_URL}/uploads/$p';
    }

    // Fallback: assume it's an ads filename under uploads/ads/
    return '${ApiConfig.BASE_URL}/uploads/ads/$p';
  }

  /// Build an image widget that can handle both network URLs and asset paths
  static Widget buildImageWidget(
    String imagePath, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    final normalizedPath = normalizeImagePath(imagePath);

    // Default error widget
    final defaultErrorWidget = Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: Icon(
        Icons.image,
        color: Colors.grey[400],
        size: (width != null && height != null) 
            ? (width < height ? width : height) * 0.4 
            : 30,
      ),
    );

    // Default placeholder
    final defaultPlaceholder = Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[400]!),
        ),
      ),
    );

    // Check if it's a network URL
    if (normalizedPath.startsWith('http://') || normalizedPath.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: normalizedPath,
        width: width,
        height: height,
        fit: fit,
        placeholder: (context, url) => placeholder ?? defaultPlaceholder,
        errorWidget: (context, url, error) => errorWidget ?? defaultErrorWidget,
      );
    } else {
      // It's an asset path
      return Image.asset(
        normalizedPath,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          debugPrint('Error loading image: $normalizedPath - $error');
          return errorWidget ?? defaultErrorWidget;
        },
      );
    }
  }

  /// Check if a string is a valid image URL
  static bool isNetworkUrl(String path) {
    return path.startsWith('http://') || path.startsWith('https://');
  }

  /// Get a fallback image path for the given category
  static String getFallbackImagePath(String category) {
    switch (category.toLowerCase()) {
      case 'game':
      case 'gaming':
        return 'assets/images/gm1.png';
      case 'product':
        return 'assets/images/img.png';
      case 'profile':
      case 'user':
        return 'assets/images/profile/av1.png';
      default:
        return 'assets/images/gm1.png';
    }
  }
}