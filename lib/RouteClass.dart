import 'package:flutter/material.dart';
import 'package:gaming_app/pages/user/GameStore.dart';
import 'package:gaming_app/pages/user/NewAd.dart';
import 'package:gaming_app/pages/user/NotificationPage.dart';
import 'package:gaming_app/SplashScreen.dart';
import 'package:gaming_app/aboutUs.dart';
import 'package:gaming_app/pages/user/action.dart' show ActionPage;
import 'package:gaming_app/pages/user/categories.dart';
import 'package:gaming_app/confirmaddress.dart';
import 'package:gaming_app/contactUs.dart';
import 'package:gaming_app/pages/user/editAds.dart';
import 'package:gaming_app/pages/user/favorite.dart';
import 'package:gaming_app/pages/user/homepage.dart';
import 'package:gaming_app/main.dart';
import 'package:gaming_app/pages/user/chat_screen.dart';
import 'package:gaming_app/pages/user/chat_list_screen.dart';
import 'package:gaming_app/pages/user/myAds.dart';
import 'package:gaming_app/pages/user/mycart.dart';
import 'package:gaming_app/pages/user/myorder.dart';
import 'package:gaming_app/pages/user/mywallet.dart';
import 'package:gaming_app/newpassword.dart';
import 'package:gaming_app/pages/user/orderdetail.dart';
import 'package:gaming_app/page2.dart';
import 'package:gaming_app/pages/user/profile.dart';
import 'package:gaming_app/recoverpassword.dart';
import 'package:gaming_app/shippingInformation.dart';
import 'package:gaming_app/signin.dart';
import 'package:gaming_app/signup.dart';
import 'package:gaming_app/pages/user/storeItemDetail.dart';
import 'package:gaming_app/success.dart';
import 'package:gaming_app/termsAndConditions.dart';
import 'package:gaming_app/verification.dart';
import 'package:gaming_app/screens/seller_shipping_screen.dart';
import 'package:gaming_app/pages/trader/trader_layout.dart';
import 'package:gaming_app/pages/trader/new_product.dart';
import 'models/ad_model.dart';

// New integrated screens
// import 'screens/integrated_home_screen.dart';
// import 'screens/integrated_profile_screen.dart';
// import 'screens/wallet_screen.dart';

class RouteClass {
  static Route<dynamic> generateRoute(RouteSettings settings){
    switch(settings.name){
      case '/':
        return MaterialPageRoute(builder: (_)=> Splashscreen());
      case '/page1':
        return MaterialPageRoute(builder: (_)=> LoginScreen());
      case '/page2':
        return MaterialPageRoute(builder: (_)=> RegisterScreen());
      case '/verification':
        return MaterialPageRoute(builder: (_)=> OTPVerificationScreen());
      case '/recover':
        return MaterialPageRoute(builder: (_)=> RecoverPasswordScreen());
      case '/newpassword':
        final args = settings.arguments as Map<String, dynamic>?;
        final email = args?['email'] as String? ?? '';
        return MaterialPageRoute(builder: (_)=> NewPasswordScreen(email: email));
      case '/home':
        return MaterialPageRoute(builder: (_)=> HomeScreen());
      case '/notification':
        return MaterialPageRoute(builder: (_)=> NotificationsPage());
      case '/notifications':
        return MaterialPageRoute(builder: (_)=> NotificationsPage());
      case '/seeAll':
        return MaterialPageRoute(builder: (_)=> CategoriesPage());
      case '/newAd':
        return MaterialPageRoute(builder: (_)=> NewAdPage());
      case '/storedetail':
        final ad = settings.arguments as Ad?;
        return MaterialPageRoute(
          builder: (_) => StoreDetailPage(ad: ad),
        );
      case '/chat':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ChatScreen(
            chatId: args?['chatId'],
            otherPartyName: args?['otherPartyName'],
            otherPartyId: args?['otherPartyId'],
            adId: args?['adId'],
            adTitle: args?['adTitle'],
          ),
        );
      case '/message':
        return MaterialPageRoute(builder: (_) => ChatListScreen());
      case '/messages':
        return MaterialPageRoute(builder: (_) => ChatListScreen());
      case '/chats':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => ChatScreen(
            chatId: args?['chatId'],
            otherPartyName: args?['otherPartyName'],
            otherPartyId: args?['otherPartyId'],
            adId: args?['adId'],
            adTitle: args?['adTitle'],
          ),
        );
      case '/action':
        return MaterialPageRoute(builder: (_)=> ActionPage());
      case '/gamestore':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => GamesStorePage(
            sellerId: args?['sellerId'],
            sellerName: args?['sellerName'],
            sellerData: args?['sellerData'],
          ),
        );
      case '/order':
        return MaterialPageRoute(builder: (_)=> MyOrdersPage());
      case '/orders':
        return MaterialPageRoute(builder: (_)=> MyOrdersPage());
      case '/orderdetail':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => OrderDetailsPage(
            orderId: args?['orderId'] as String?,
            displayOrderId: args?['displayOrderId'] as String?,
          ),
        );
      case '/cart':
        return MaterialPageRoute(builder: (_)=> MyCartPage());
      case '/checkout':
        return MaterialPageRoute(builder: (_)=> ConfirmAddressPage());
      case '/shipping':
        return MaterialPageRoute(builder: (_)=> ShippingInformationPage());
      case '/success':
        return MaterialPageRoute(builder: (_)=> SuccessPage());
      case '/profile':
        return MaterialPageRoute(builder: (_)=> MyProfilePage());
      case '/wallet':
        return MaterialPageRoute(builder: (_)=> MyWalletPage());
      case '/contact':
        return MaterialPageRoute(builder: (_)=> ContactUsPage());
      case '/terms':
        return MaterialPageRoute(builder: (_)=> TermsAndConditionsPage());
      case '/about':
        return MaterialPageRoute(builder: (_)=> AboutUsPage());
      case '/myads':
        return MaterialPageRoute(builder: (_)=> MyAdsPage());
      case '/editAd':
        return MaterialPageRoute(builder: (_)=> EditAdPage());
      case '/favorite':
        return MaterialPageRoute(builder: (_)=> FavoritePage());
      case '/favorites':
        return MaterialPageRoute(builder: (_)=> FavoritePage());
      case '/sellerShipping':
        return MaterialPageRoute(builder: (_)=> const SellerShippingScreen());
      case '/signin':
        return MaterialPageRoute(builder: (_)=> SignInScreen());
      case '/signup':
        return MaterialPageRoute(builder: (_)=> SignUpScreen());
      case '/trader-signup':
        return MaterialPageRoute(builder: (_)=> SignUpScreen(initialRole: 'trader'));
      // Trader routes
      case '/trader':
      case '/trader/dashboard':
        return MaterialPageRoute(builder: (_)=> TraderLayout(initialRoute: '/trader/dashboard'));
      case '/trader/products':
        return MaterialPageRoute(builder: (_)=> TraderLayout(initialRoute: '/trader/products'));
      case '/trader/products/new':
        return MaterialPageRoute(builder: (_)=> NewProduct());
      case '/trader/orders':
        return MaterialPageRoute(builder: (_)=> TraderLayout(initialRoute: '/trader/orders'));
      case '/trader/wallet':
        return MaterialPageRoute(builder: (_)=> TraderLayout(initialRoute: '/trader/wallet'));
      case '/trader/reports':
        return MaterialPageRoute(builder: (_)=> TraderLayout(initialRoute: '/trader/reports'));
      case '/trader/chat':
        return MaterialPageRoute(builder: (_)=> TraderLayout(initialRoute: '/trader/chat'));
      case '/trader/profile':
        return MaterialPageRoute(builder: (_)=> TraderLayout(initialRoute: '/trader/profile'));
      case '/trader/settings':
        return MaterialPageRoute(builder: (_)=> TraderLayout(initialRoute: '/trader/settings'));
      default:
        return _errorRoute();
    }
  }

  static Route<dynamic> _errorRoute(){
    return MaterialPageRoute(builder: (context){
      return Scaffold(
        appBar: AppBar(
          title: const Text('Page Not Found'),
          backgroundColor: Colors.red,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red),
              SizedBox(height: 16),
              Text(
                'Page Not Found',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'The page you are looking for does not exist.',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacementNamed('/home');
                },
                child: Text('Go to Home'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}