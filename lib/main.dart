import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:gaming_app/RouteClass.dart';
import 'package:gaming_app/SplashScreen.dart';
import 'package:gaming_app/page2.dart';

// Services
import 'services/http_service.dart';
import 'services/auth_service.dart';
import 'services/ad_service.dart';
import 'services/user_service.dart';
import 'services/trader_service.dart';
import 'services/chat_service.dart';
import 'services/socket_service.dart';
import 'services/favorites_service.dart';
import 'services/cart_service.dart';
import 'services/order_service.dart';
import 'services/payment_service.dart';
import 'services/notification_service.dart';
import 'services/social_auth_service.dart';
import 'services/seller_shipping_service.dart';
import 'services/language_service.dart';
import 'services/theme_service.dart';

// Localization
import 'l10n/app_localizations.dart';

// Theme
import 'utils/theme_utils.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize HTTP service
  HttpService().initialize();
  
  // Initialize auth service
  await AuthService().initialize();
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LanguageService()),
        ChangeNotifierProvider(create: (_) => ThemeService()),
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProvider(create: (_) => AdService()),
        ChangeNotifierProvider(create: (_) => UserService()),
        ChangeNotifierProvider(create: (_) => TraderService()),
        ChangeNotifierProvider(create: (_) => ChatService()),
        ChangeNotifierProvider(create: (_) => SocketService()),
        ChangeNotifierProvider(create: (_) => FavoritesService()),
        ChangeNotifierProvider(create: (_) => CartService()),
        ChangeNotifierProvider(create: (_) => OrderService()),
        ChangeNotifierProvider(create: (_) => PaymentService()),
        ChangeNotifierProvider(create: (_) => NotificationService()),
        ChangeNotifierProvider(create: (_) => SocialAuthService()),
        ChangeNotifierProvider(create: (_) => SellerShippingService()),
      ],
      child: Consumer2<LanguageService, ThemeService>(
        builder: (context, languageService, themeService, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Gaming App',
            locale: languageService.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''),
              Locale('ar', ''),
            ],
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeService.themeMode,
            onGenerateRoute: RouteClass.generateRoute,
            home: Splashscreen(),
          );
        },
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  int selectedIndex = 0; // 0 for Trader, 1 for Seller

  void onButtonPressed(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isArabic = localizations.locale.languageCode == 'ar';
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset(
              'assets/images/img_1.png',
              height: 336,
              width: 284,
            ),
            SizedBox(height: 20),

            // Buttons
            // Merged Buttons Container
            Container(
              margin: EdgeInsets.symmetric(horizontal: 70),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: AppTheme.secondaryColor),
              ),
              child: Row(
                textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
                children: [
                  // Trader Button
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        onButtonPressed(0);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedIndex == 0
                            ? null
                            : theme.cardColor,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(25),
                            bottomLeft: Radius.circular(25),
                            topRight: isArabic ? Radius.circular(25) : Radius.zero,
                            bottomRight: isArabic ? Radius.circular(25) : Radius.zero,
                          ),
                        ),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        height: 50,
                        decoration: selectedIndex == 0
                            ? BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.primaryColor, AppTheme.primaryColorDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(25),
                            bottomLeft: Radius.circular(25),
                            topRight: isArabic ? Radius.circular(25) : Radius.zero,
                            bottomRight: isArabic ? Radius.circular(25) : Radius.zero,
                          ),
                        )
                            : null,
                        child: Text(
                          localizations.trader,
                          style: TextStyle(
                            color: selectedIndex == 0 ? Colors.white : AppTheme.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // Seller Button
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        onButtonPressed(1);
                      },
                      style: TextButton.styleFrom(
                        backgroundColor: selectedIndex == 1
                            ? null
                            : theme.cardColor,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(25),
                            bottomRight: Radius.circular(25),
                            topLeft: isArabic ? Radius.circular(25) : Radius.zero,
                            bottomLeft: isArabic ? Radius.circular(25) : Radius.zero,
                          ),
                        ),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        height: 50,
                        decoration: selectedIndex == 1
                            ? BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppTheme.primaryColor, AppTheme.primaryColorDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(25),
                            bottomRight: Radius.circular(25),
                            topLeft: isArabic ? Radius.circular(25) : Radius.zero,
                            bottomLeft: isArabic ? Radius.circular(25) : Radius.zero,
                          ),
                        )
                            : null,
                        child: Text(
                          localizations.seller,
                          style: TextStyle(
                            color: selectedIndex == 1 ? Colors.white : AppTheme.secondaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 50),
            // Next button
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.primaryColor, AppTheme.primaryColorDark],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pushNamed('/page2');
                },
                style: TextButton.styleFrom(
                  shape: CircleBorder(),
                  backgroundColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                ),
                child: Icon(
                  isArabic ? Icons.arrow_back : Icons.arrow_forward,
                  color: Colors.white,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}