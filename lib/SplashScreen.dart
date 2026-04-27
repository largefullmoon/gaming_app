import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/RouteClass.dart';
import 'services/auth_service.dart';
import 'services/socket_service.dart';
import 'utils/widgets.dart';
import 'l10n/app_localizations.dart';

class Splashscreen extends StatefulWidget {
  const Splashscreen({Key? key}) : super(key: key);

  @override
  State<Splashscreen> createState() => _SplashscreenState();
}

class _SplashscreenState extends State<Splashscreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthAndNavigate();
  }

  Future<void> _checkAuthAndNavigate() async {
    // Wait for a minimum splash time
    await Future.delayed(Duration(seconds: 2));

    if (!mounted) return;

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final socketService = Provider.of<SocketService>(context, listen: false);
      
      // Check if user is already authenticated and token is valid
      if (authService.isAuthenticated) {
        final isTokenValid = await authService.checkTokenValidity();
        
        if (isTokenValid) {
          // Connect to socket for authenticated user
          socketService.handleAuthChange();
          
          // Navigate based on user role
          final user = authService.currentUser;
          if (user != null && user.isTrader) {
            // Redirect traders to trader panel
            Navigator.of(context).pushReplacementNamed('/trader/dashboard');
          } else {
            // Redirect regular users to home screen
            Navigator.of(context).pushReplacementNamed('/home');
          }
          return;
        } else {
          // Token is invalid, logout the user
          await authService.logout();
        }
      }
      
      // Navigate to welcome/login page
      Navigator.of(context).pushReplacementNamed('/page1');
    } catch (e) {
      // On error, navigate to welcome page
      Navigator.of(context).pushReplacementNamed('/page1');
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/img_1.png',
              height: 336,
              width: 284,
            ),
            SizedBox(height: 40),
            LoadingWidget(
              message: localizations?.loading ?? 'Loading...',
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}

// If you want to use this as your main app:
class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Centered Image App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      initialRoute: '/',
      onGenerateRoute: RouteClass.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}

void main() {
  runApp(const MyApp());
}