import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart' as UserModel;
import '../models/auth_response.dart';
import 'http_service.dart';
import 'socket_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final HttpService _httpService = HttpService();
  UserModel.User? _currentUser;
  bool _isLoading = false;

  UserModel.User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null && _httpService.isAuthenticated;
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    await _loadUserFromStorage();
  }

  Future<void> _loadUserFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString('user_data');
      if (userJson != null) {
        _currentUser = UserModel.User.fromJsonString(userJson);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user from storage: $e');
    }
  }

  Future<void> _saveUserToStorage(UserModel.User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(user.toJson()));
    } catch (e) {
      debugPrint('Error saving user to storage: $e');
    }
  }

  Future<AuthResponse> login(String emailOrPhone, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _httpService.post(
        '/api/user/auth/login',
        data: {
          'emailOrPhone': emailOrPhone,
          'password': password,
        },
      );

      final authResponse = AuthResponse.fromJson(response.data);
      
      // Save tokens and user data
      await _httpService.setTokens(
        authResponse.accessToken,
        authResponse.refreshToken,
      );
      
      _currentUser = authResponse.user;
      await _saveUserToStorage(_currentUser!);
      
      _isLoading = false;
      notifyListeners();
      
      return authResponse;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<AuthResponse> signup({
    required String name,
    required String password,
    String? email,
    String? phone,
    String? city,
    String? otpCode,
    String role = 'user',
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Build signup data - always include all fields to match web version exactly
      // Web version sends: name, email, password, phone, city, role, otp_code
      final Map<String, dynamic> signupData = {
        'name': name,
        'password': password,
        'email': (email != null && email.trim().isNotEmpty) ? email.trim() : '',
        'city': (city != null && city.trim().isNotEmpty) ? city.trim() : '',
        'role': role,
      };

      // Always include phone - match web version which always sends phone field
      // Use 'phone' not 'phone_number' to match web version
      signupData['phone'] = (phone != null && phone.trim().isNotEmpty) ? phone.trim() : '';
      
      // Always include OTP code if provided (required for phone-based signup)
      if (otpCode != null && otpCode.trim().isNotEmpty) {
        signupData['otp_code'] = otpCode.trim();
      }
      
      // Debug: Print the signup data to verify
      debugPrint('Signup payload: $signupData');

      final response = await _httpService.post(
        '/api/user/auth/signup',
        data: signupData,
      );

      final authResponse = AuthResponse.fromJson(response.data);
      
      // Save tokens and user data
      await _httpService.setTokens(
        authResponse.accessToken,
        authResponse.refreshToken,
      );
      
      _currentUser = authResponse.user;
      await _saveUserToStorage(_currentUser!);
      
      _isLoading = false;
      notifyListeners();
      
      return authResponse;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      debugPrint('Starting logout process...');
      
      // Disconnect socket first and wait for it to complete
      try {
        final socketService = SocketService();
        if (socketService.isConnected) {
          socketService.disconnect();
          // Wait for socket to fully disconnect
          await Future.delayed(Duration(milliseconds: 300));
        }
      } catch (e) {
        debugPrint('Error disconnecting socket during logout: $e');
      }

      // Clear HTTP service tokens and user data
      await _httpService.logout();
      
      // Clear current user
      _currentUser = null;
      
      // Clear user data from storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_data');
      
      // Wait to ensure all state is cleared and listeners are notified
      await Future.delayed(Duration(milliseconds: 500));
      
      _isLoading = false;
      notifyListeners();
      
      debugPrint('Logout completed successfully');
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      debugPrint('Error during logout: $e');
      // Even if there's an error, clear local state
      _currentUser = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('user_data');
      // Wait a bit even on error
      await Future.delayed(Duration(milliseconds: 300));
    }
  }

  Future<void> setUserFromAuthResponse(AuthResponse authResponse) async {
    try {
      // Set the HTTP service token
      _httpService.setTokens(authResponse.accessToken, authResponse.refreshToken);
      
      // Create user from auth response
      _currentUser = UserModel.User(
        id: authResponse.user.id,
        name: authResponse.user.name,
        email: authResponse.user.email,
        role: authResponse.user.role,
        avatar: authResponse.user.avatar ?? '',
      );
      
      // Save user data to storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_data', jsonEncode(_currentUser!.toJson()));
      await prefs.setString('access_token', authResponse.accessToken);
      await prefs.setString('refresh_token', authResponse.refreshToken);
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error setting user from auth response: $e');
      rethrow;
    }
  }

  Future<UserModel.User> getProfile() async {
    try {
      final response = await _httpService.get('/api/user/profile');
      final user = UserModel.User.fromJson(response.data);
      
      _currentUser = user;
      await _saveUserToStorage(user);
      notifyListeners();
      
      return user;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserModel.User> updateProfile({
    String? name,
    String? phone,
    String? avatar,
    String? profileImage,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (name != null) data['name'] = name;
      if (phone != null) data['phone'] = phone;
      if (avatar != null) data['avatar'] = avatar;
      if (profileImage != null) data['profile_image'] = profileImage;

      await _httpService.put('/api/user/profile', data: data);
      
      // Fetch updated profile
      return await getProfile();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> refreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString('refresh_token');
      if (refreshToken == null) {
        throw Exception('No refresh token found');
      }

      final response = await _httpService.post(
        '/api/user/auth/refresh',
        options: Options(headers: {'Authorization': 'Bearer $refreshToken'}),
      );

      final newAccessToken = response.data['access_token'];
      await _httpService.setTokens(newAccessToken, refreshToken);
    } catch (e) {
      // If refresh fails, logout the user
      await logout();
      rethrow;
    }
  }

  Future<bool> checkTokenValidity() async {
    try {
      await _httpService.get('/api/user/profile');
      return true;
    } catch (e) {
      return false;
    }
  }

  // Forgot password functionality
  Future<SimpleResponse> requestPasswordReset(String email) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _httpService.post(
        '/api/user/auth/forgot-password',
        data: {'email': email},
      );

      _isLoading = false;
      notifyListeners();

      if (response.statusCode == 200) {
        final responseData = response.data;
        return SimpleResponse(success: true, message: responseData['msg'] ?? 'Password reset link sent to your email');
      } else {
        final responseData = response.data;
        return SimpleResponse(success: false, message: responseData['msg'] ?? 'Failed to send reset email');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return SimpleResponse(success: false, message: 'Error: ${e.toString()}');
    }
  }

  Future<SimpleResponse> verifyResetCode(String email, String code) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _httpService.post(
        '/api/user/auth/verify-reset-code',
        data: {
          'email': email,
          'code': code,
        },
      );

      _isLoading = false;
      notifyListeners();

      if (response.statusCode == 200) {
        final responseData = response.data;
        return SimpleResponse(
          success: true, 
          message: responseData['msg'] ?? 'Code verified successfully',
        );
      } else {
        final responseData = response.data;
        return SimpleResponse(success: false, message: responseData['msg'] ?? 'Invalid code');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return SimpleResponse(success: false, message: 'Error: ${e.toString()}');
    }
  }

  Future<SimpleResponse> resetPassword(String email, String code, String newPassword) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _httpService.post(
        '/api/user/auth/reset-password',
        data: {
          'email': email,
          'code': code,
          'new_password': newPassword,
        },
      );

      _isLoading = false;
      notifyListeners();

      if (response.statusCode == 200) {
        final responseData = response.data;
        return SimpleResponse(success: true, message: responseData['msg'] ?? 'Password reset successfully');
      } else {
        final responseData = response.data;
        return SimpleResponse(success: false, message: responseData['msg'] ?? 'Failed to reset password');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return SimpleResponse(success: false, message: 'Error: ${e.toString()}');
    }
  }

  // OTP Methods for Signup
  Future<SimpleResponse> sendOTP(String phoneNumber, {String purpose = 'signup'}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _httpService.post(
        '/api/user/auth/otp/send',
        data: {
          'phone_number': phoneNumber,
          'purpose': purpose,
        },
      );

      _isLoading = false;
      notifyListeners();

      if (response.statusCode == 200) {
        final responseData = response.data;
        return SimpleResponse(success: true, message: responseData['msg'] ?? 'OTP sent successfully');
      } else {
        final responseData = response.data;
        return SimpleResponse(success: false, message: responseData['msg'] ?? 'Failed to send OTP');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return SimpleResponse(success: false, message: 'Error: ${e.toString()}');
    }
  }

  Future<SimpleResponse> verifyOTP(String phoneNumber, String otpCode, {String purpose = 'signup'}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _httpService.post(
        '/api/user/auth/otp/verify',
        data: {
          'phone_number': phoneNumber,
          'otp_code': otpCode,
          'purpose': purpose,
        },
      );

      _isLoading = false;
      notifyListeners();

      if (response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['verified'] == true) {
          return SimpleResponse(success: true, message: responseData['msg'] ?? 'OTP verified successfully');
        } else {
          return SimpleResponse(success: false, message: responseData['msg'] ?? 'Invalid OTP code');
        }
      } else {
        final responseData = response.data;
        return SimpleResponse(success: false, message: responseData['msg'] ?? 'Failed to verify OTP');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return SimpleResponse(success: false, message: 'Error: ${e.toString()}');
    }
  }

  // Signup with phone verification (matching web version)
  Future<AuthResponse> signupWithPhone({
    required String name,
    required String phone,
    required String password,
    required String otpCode,
    String? email,
    String? city,
    String role = 'user',
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Validate phone number is not empty
      if (phone.isEmpty) {
        throw Exception('Phone number is required');
      }
      
      // Use 'phone' to match web version exactly (web version uses 'phone' not 'phone_number')
      final response = await _httpService.post(
        '/api/user/auth/signup',
        data: {
          'name': name,
          'phone': phone,  // Match web version - uses 'phone' not 'phone_number'
          'password': password,
          'email': email ?? '',
          'city': city ?? '',
          'role': role,
          'otp_code': otpCode,
        },
      );

      final authResponse = AuthResponse.fromJson(response.data);
      
      await _httpService.setTokens(
        authResponse.accessToken,
        authResponse.refreshToken,
      );
      
      _currentUser = authResponse.user;
      await _saveUserToStorage(_currentUser!);
      
      _isLoading = false;
      notifyListeners();
      
      return authResponse;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Check if user exists by phone number
  Future<bool> checkUserByPhone(String phoneNumber) async {
    try {
      // Backend: GET /api/user/auth/check-user-by-phone?phone=...
      final response = await _httpService.get(
        '/api/user/auth/check-user-by-phone',
        queryParameters: {'phone': phoneNumber},
      );
      return response.data['exists'] == true;
    } catch (e) {
      debugPrint('Error checking user by phone: $e');
      return false;
    }
  }

  // OTP Signin (matching web version)
  Future<AuthResponse> signinWithOTP(String phoneNumber, String otpCode) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Backend: POST /api/user/auth/login-with-otp
      final userResponse = await _httpService.post(
        '/api/user/auth/login-with-otp',
        data: {
          'phone_number': phoneNumber,
          'otp_code': otpCode,
        },
      );

      final authResponse = AuthResponse.fromJson(userResponse.data);

      await _httpService.setTokens(
        authResponse.accessToken,
        authResponse.refreshToken,
      );

      _currentUser = authResponse.user;
      await _saveUserToStorage(_currentUser!);

      _isLoading = false;
      notifyListeners();

      return authResponse;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  // Forgot password with OTP - send OTP
  Future<SimpleResponse> sendPasswordResetOTP(String emailOrPhone) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Determine if it's email or phone
      final isEmail = emailOrPhone.contains('@');
      
      if (isEmail) {
        // Use email-based password reset
        return await requestPasswordReset(emailOrPhone);
      } else {
        // Use phone-based OTP for password reset
        final response = await _httpService.post(
          '/api/user/auth/otp/send',
          data: {
            'phone_number': emailOrPhone,
            'purpose': 'password_reset',
          },
        );

        _isLoading = false;
        notifyListeners();

        if (response.statusCode == 200) {
          final responseData = response.data;
          return SimpleResponse(success: true, message: responseData['msg'] ?? 'OTP sent successfully');
        } else {
          final responseData = response.data;
          return SimpleResponse(success: false, message: responseData['msg'] ?? 'Failed to send OTP');
        }
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return SimpleResponse(success: false, message: 'Error: ${e.toString()}');
    }
  }

  // Verify OTP for password reset
  Future<SimpleResponse> verifyPasswordResetOTP(String emailOrPhone, String otpCode) async {
    _isLoading = true;
    notifyListeners();

    try {
      final isEmail = emailOrPhone.contains('@');
      
      if (isEmail) {
        // Use email-based verification
        return await verifyResetCode(emailOrPhone, otpCode);
      } else {
        // Use phone-based OTP verification
        return await verifyOTP(emailOrPhone, otpCode, purpose: 'password_reset');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return SimpleResponse(success: false, message: 'Error: ${e.toString()}');
    }
  }

  // Reset password with OTP (for phone-based reset)
  Future<SimpleResponse> resetPasswordWithOTP(String phoneNumber, String otpCode, String newPassword) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await _httpService.post(
        '/api/user/auth/reset-password',
        data: {
          'phone_number': phoneNumber,
          'otp_code': otpCode,
          'new_password': newPassword,
        },
      );

      _isLoading = false;
      notifyListeners();

      if (response.statusCode == 200) {
        final responseData = response.data;
        return SimpleResponse(success: true, message: responseData['msg'] ?? 'Password reset successfully');
      } else {
        final responseData = response.data;
        return SimpleResponse(success: false, message: responseData['msg'] ?? 'Failed to reset password');
      }
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return SimpleResponse(success: false, message: 'Error: ${e.toString()}');
    }
  }
}