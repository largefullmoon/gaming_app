import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:crypto/crypto.dart';
import '../models/auth_response.dart';
import 'http_service.dart';
import 'auth_service.dart';

class SocialAuthService extends ChangeNotifier {
  static final SocialAuthService _instance = SocialAuthService._internal();
  factory SocialAuthService() => _instance;
  SocialAuthService._internal();

  final HttpService _httpService = HttpService();
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Google Sign-In configuration
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'email',
      'profile',
    ],
  );

  /// Sign in with Google
  Future<AuthResponse?> signInWithGoogle() async {
    try {
      _setLoading(true);

      // Check if running on mobile platforms
      if (kIsWeb) {
        throw PlatformException(
          code: 'UNSUPPORTED_PLATFORM',
          message: 'Google Sign-In is not supported on web',
        );
      }

      // Start Google Sign-In process
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        // User cancelled the sign-in
        return null;
      }

      // Get authentication details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      if (googleAuth.idToken == null) {
        throw Exception('Failed to get Google ID token');
      }

      // Send token to backend for verification
      final response = await _httpService.post(
        '/api/user/auth/google',
        data: {
          'idToken': googleAuth.idToken,
          'email': googleUser.email,
          'name': googleUser.displayName,
          'picture': googleUser.photoUrl,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final authResponse = AuthResponse.fromJson(data);
        
        // Update AuthService with user data
        await _authService.setUserFromAuthResponse(authResponse);
        
        return authResponse;
      } else {
        final error = response.data;
        throw Exception(error['msg'] ?? 'Google authentication failed');
      }

    } on PlatformException catch (e) {
      if (e.code == 'sign_in_canceled') {
        return null; // User cancelled
      }
      throw Exception('Google Sign-In failed: ${e.message}');
    } catch (e) {
      throw Exception('Google authentication error: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in with Facebook
  Future<AuthResponse?> signInWithFacebook() async {
    try {
      _setLoading(true);

      // Start Facebook login
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status == LoginStatus.success) {
        // Get user data from Facebook
        final userData = await FacebookAuth.instance.getUserData(
          fields: "name,email,picture.width(200)",
        );

        // Send token to backend for verification
        final response = await _httpService.post(
          '/api/user/auth/facebook',
          data: {
            'accessToken': result.accessToken?.tokenString,
            'email': userData['email'],
            'name': userData['name'],
            'picture': userData['picture']?['data']?['url'],
          },
        );

        if (response.statusCode == 200) {
          final data = response.data;
          final authResponse = AuthResponse.fromJson(data);
          
          // Update AuthService with user data
          await _authService.setUserFromAuthResponse(authResponse);
          
          return authResponse;
        } else {
          final error = response.data;
          throw Exception(error['msg'] ?? 'Facebook authentication failed');
        }

      } else if (result.status == LoginStatus.cancelled) {
        return null; // User cancelled
      } else {
        throw Exception('Facebook login failed: ${result.message}');
      }

    } catch (e) {
      throw Exception('Facebook authentication error: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Sign in with Apple (iOS/macOS only)
  Future<AuthResponse?> signInWithApple() async {
    try {
      _setLoading(true);

      // Check if Apple Sign-In is available
      if (!Platform.isIOS && !Platform.isMacOS) {
        throw Exception('Apple Sign-In is only available on iOS and macOS');
      }

      if (!await SignInWithApple.isAvailable()) {
        throw Exception('Apple Sign-In is not available on this device');
      }

      // Generate a nonce for security
      final rawNonce = _generateNonce();
      final nonce = _sha256ofString(rawNonce);

      // Start Apple Sign-In process
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      // Construct display name from Apple's name components
      String? displayName;
      if (credential.givenName != null || credential.familyName != null) {
        displayName = '${credential.givenName ?? ''} ${credential.familyName ?? ''}'.trim();
        if (displayName.isEmpty) displayName = null;
      }

      // Send token to backend for verification
      final response = await _httpService.post(
        '/api/user/auth/apple',
        data: {
          'identityToken': credential.identityToken,
          'authorizationCode': credential.authorizationCode,
          'email': credential.email,
          'user': {
            'name': displayName,
          },
          'nonce': rawNonce,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final authResponse = AuthResponse.fromJson(data);
        
        // Update AuthService with user data
        await _authService.setUserFromAuthResponse(authResponse);
        
        return authResponse;
      } else {
        final error = response.data;
        throw Exception(error['msg'] ?? 'Apple authentication failed');
      }

    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return null; // User cancelled
      }
      throw Exception('Apple Sign-In failed: ${e.message}');
    } catch (e) {
      throw Exception('Apple authentication error: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Sign out from all social providers
  Future<void> signOutFromSocialProviders() async {
    try {
      // Sign out from Google
      if (await _googleSignIn.isSignedIn()) {
        await _googleSignIn.signOut();
      }

      // Sign out from Facebook
      await FacebookAuth.instance.logOut();

      // Apple doesn't require explicit sign out
    } catch (e) {
      debugPrint('Error signing out from social providers: $e');
    }
  }

  /// Check if user is signed in with Google
  Future<bool> isGoogleSignedIn() async {
    try {
      return await _googleSignIn.isSignedIn();
    } catch (e) {
      return false;
    }
  }

  /// Check if user is signed in with Facebook
  Future<bool> isFacebookSignedIn() async {
    try {
      final accessToken = await FacebookAuth.instance.accessToken;
      return accessToken != null;
    } catch (e) {
      return false;
    }
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /// Generate a cryptographically secure nonce
  String _generateNonce([int length = 32]) {
    const charset = '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(length, (_) => charset[random.nextInt(charset.length)]).join();
  }

  /// Returns the sha256 hash of [input] in hex notation
  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}