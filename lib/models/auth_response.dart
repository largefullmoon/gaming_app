import 'user_model.dart';

class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final User user;
  final String message;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
    required this.message,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] ?? '',
      refreshToken: json['refresh_token'] ?? '',
      user: User.fromJson(json['user'] ?? {}),
      message: json['msg'] ?? json['message'] ?? '', // Backend uses 'msg'
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'user': user.toJson(),
      'message': message,
    };
  }
}

// Simple response class for operations that don't return user data
class SimpleResponse {
  final bool success;
  final String message;

  SimpleResponse({
    required this.success,
    required this.message,
  });

  factory SimpleResponse.fromJson(Map<String, dynamic> json) {
    return SimpleResponse(
      success: json['success'] ?? false,
      message: json['msg'] ?? json['message'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
    };
  }
}
