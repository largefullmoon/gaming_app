import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme_utils.dart';
import 'dart:io';


class NavBar extends StatefulWidget {
  final Function(String)? onMenuItemTap;
  final String currentRoute;

  NavBar({Key? key, this.onMenuItemTap, required this.currentRoute}) : super(key: key);

  @override
  _NavBarState createState() => _NavBarState();
}


class _NavBarState extends State<NavBar> {

  late int selectedIndex;
  @override
  void initState() {
    super.initState();
    selectedIndex = _getIndexFromRoute(widget.currentRoute);
  }
  int _getIndexFromRoute(String route) {
    for (int i = 0; i < menuItems.length; i++) {
      if (menuItems[i].route == route) return i;
    }
    return 0; // default to home if not found
  }
  // Menu items with routes
  final List<MenuItemData> menuItems = [
    MenuItemData(Icons.home, "Home Screen", "home"),
    MenuItemData(Icons.shopping_bag, "My orders", "orders"),
    MenuItemData(Icons.local_shipping_outlined, "Shipping (Seller)", "seller_shipping"),
    MenuItemData(Icons.favorite, "My favorites", "favorites"),
    MenuItemData(Icons.mail, "Messages", "messages"),
    MenuItemData(Icons.person, "Profile", "profile"),
    MenuItemData(Icons.shopping_cart, "My Cart", "cart"),
    MenuItemData(Icons.account_balance_wallet, "My wallet", "wallet"),
    MenuItemData(Icons.campaign, "My Ads", "ads"),
    MenuItemData(Icons.info, "About Us", "about"),
    MenuItemData(Icons.call, "Contact Us", "contact"),
    MenuItemData(Icons.help, "Help", "help"),
    MenuItemData(Icons.library_books, "Terms & Condition", "terms"),
    MenuItemData(Icons.logout, "Log Out", "logout"),
    // Join as trader - hidden for now
  ];

  @override
  Widget build(BuildContext context) {

    return Drawer(
      width: 250,
      child: Column(
        children: [
          // Centralized Header
          DrawerHeader(
            decoration: BoxDecoration(color: Theme.of(context).cardColor),
            margin: EdgeInsets.zero,
            padding: EdgeInsets.all(16),
            child: Center(
              child: Consumer<AuthService>(
                builder: (context, authService, child) {
                  final user = authService.currentUser;
                  
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 35,
                        backgroundImage: user?.profileImage != null && user!.profileImage!.isNotEmpty
                            ? (user.profileImage!.startsWith('assets/') 
                                ? AssetImage(user.profileImage!) as ImageProvider
                                : FileImage(File(user.profileImage!)) as ImageProvider)
                            : AssetImage('assets/images/idimage.png') as ImageProvider,
                      ),
                      SizedBox(height: 8),
                      Text(
                        user?.name ?? "USERNAME",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user?.email ?? "Lorem.ipsum@info.com",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

          // Menu Items
          Expanded(
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(height: 10),

                  // First section
                  for (int i = 0; i < 7; i++)
                    _buildMenuItem(
                        menuItems[i].icon,
                        menuItems[i].title,
                        i,
                        menuItems[i].route
                    ),

                  Divider(color: Colors.grey[300], thickness: 1),

                  // Second section
                  for (int i = 7; i < 12; i++)
                    _buildMenuItem(
                        menuItems[i].icon,
                        menuItems[i].title,
                        i,
                        menuItems[i].route
                    ),

                  Divider(color: Colors.grey[300], thickness: 1),

                  // Third section
                  for (int i = 12; i < menuItems.length; i++)
                    _buildMenuItem(
                        menuItems[i].icon,
                        menuItems[i].title,
                        i,
                        menuItems[i].route
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, int index, String route) {
    final localizations = AppLocalizations.of(context);
    final theme = Theme.of(context);
    bool selected = selectedIndex == index;
    
    // Translate menu items
    String translatedTitle = title;
    if (localizations != null) {
      switch (title) {
        case 'Home Screen':
          translatedTitle = localizations.home;
          break;
        case 'My orders':
          translatedTitle = localizations.myOrders;
          break;
        case 'My favorites':
          translatedTitle = localizations.favorites;
          break;
        case 'Messages':
          translatedTitle = localizations.messages;
          break;
        case 'Profile':
          translatedTitle = localizations.profile;
          break;
        case 'My Cart':
          translatedTitle = localizations.myCart;
          break;
        case 'My wallet':
          translatedTitle = localizations.wallet;
          break;
        case 'My Ads':
          translatedTitle = localizations.myAds;
          break;
        case 'About Us':
          translatedTitle = localizations.aboutUs;
          break;
        case 'Contact Us':
          translatedTitle = localizations.contactUs;
          break;
        case 'Terms & Condition':
          translatedTitle = localizations.termsAndConditions;
          break;
        case 'Log Out':
          translatedTitle = localizations.signOut;
          break;
      }
    }

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: selected ? AppTheme.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: selected ? Colors.white : theme.iconTheme.color,
        ),
        title: Text(
          translatedTitle,
          style: TextStyle(
            color: selected ? Colors.white : theme.textTheme.bodyLarge?.color,
            fontWeight: FontWeight.w500,
          ),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 20),
        onTap: () async {
          setState(() {
            selectedIndex = index;
          });

          if (route == 'logout') {
            _showLogoutDialog(context);
          }
          else if (route == 'home') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/home');

          }
          else if (route == 'orders') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/order');

          }
          else if (route == 'seller_shipping') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/sellerShipping');
          }
          else if (route == 'cart') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/cart');

          }
          else if (route == 'profile') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/profile');

          }
          else if (route == 'wallet') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/wallet');

          }
          else if (route == 'contact') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/contact');

          }
          else if (route == 'terms') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/terms');

          }
          else if (route == 'about') {
            // Close drawer first, then navigate to RecoverPasswordScreen

            Navigator.pop(context);
            Navigator.of(context).pushNamed('/about');

          }
          else if (route == 'ads') {
            // Close drawer first, then navigate to RecoverPasswordScreen

            Navigator.pop(context);
            Navigator.of(context).pushNamed('/myads');

          }
          else if (route == 'favorites') {
            // Close drawer first, then navigate to RecoverPasswordScreen

            Navigator.pop(context);
            Navigator.of(context).pushNamed('/favorite');

          }
          else if (route == 'messages') {
            // Close drawer first, then navigate to messages/chat list

            Navigator.pop(context);
            Navigator.of(context).pushNamed('/messages');

          }
          else if (route == 'trader') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/trader-signup');
          }
          else {
            if (widget.onMenuItemTap != null) {
              widget.onMenuItemTap!(route);
            }
            Navigator.pop(context);
          }
        },
      ),

    );
  }

  void _showLogoutDialog(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(localizations?.signOut ?? 'Logout'),
          content: Text(localizations?.translate('logout_confirmation') ?? 'Are you sure you want to logout?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(localizations?.cancel ?? 'Cancel'),
            ),
            TextButton(
              onPressed: () async {
                // Close dialog first
                Navigator.of(context).pop();
                
                // Perform logout
                try {
                  final authService = Provider.of<AuthService>(context, listen: false);
                  
                  // Show loading indicator
                  if (context.mounted) {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => Center(
                        child: CircularProgressIndicator(),
                      ),
                    );
                  }
                  
                  // Perform logout
                  await authService.logout();
                  
                  // Wait for logout to fully complete
                  await Future.delayed(Duration(milliseconds: 500));
                  
                  // Close loading dialog if still open
                  if (context.mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                  
                  // Close drawer if still open
                  if (context.mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                  
                  // Wait a bit more to ensure all state is cleared
                  await Future.delayed(Duration(milliseconds: 200));
                  
                  // Navigate to login screen using root navigator
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/', (route) => false);
                  }
                } catch (e) {
                  debugPrint('Error during logout: $e');
                  
                  // Close loading dialog if open
                  if (context.mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error logging out: $e')),
                    );
                  }
                }
                
                if (widget.onMenuItemTap != null) {
                  widget.onMenuItemTap!('logout');
                }
              },
              child: Text(localizations?.signOut ?? 'Logout', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}

// Menu item data class
class MenuItemData {
  final IconData icon;
  final String title;
  final String route;

  MenuItemData(this.icon, this.title, this.route);
}

// Example usage in your main screen
class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  Widget currentPage = HomePage();



  void _handleLogout() {
    // Add your logout logic here
    print('User logged out');
    // For example: clear user data, navigate to login screen, etc.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      drawer: NavBar(
        currentRoute: 'home', // or whatever the active screen is
      ),
      appBar: AppBar(
        title: Text('My App'),
        backgroundColor: Color(0xFFF65F6F),
        foregroundColor: Colors.white,
      ),
      body: currentPage,
    );
  }
}



// Example pages (replace with your actual pages)
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(Icons.home_filled),
            onPressed: () {
              Scaffold.of(context).openDrawer();
              // OR if inside async widgets or nested builders:
              // ScaffoldMessenger.of(context).openDrawer();
            },
          ),
          SizedBox(height: 20),
          Text(
            'Home Screen',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}


class OrdersPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_bag, size: 80, color: Colors.grey[800],),
          SizedBox(height: 20),
          Text('My Orders', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}



class MessagesPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.mail, size: 80, color: Colors.grey[800]),
          SizedBox(height: 20),
          Text('Messages', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person, size: 80, color: Colors.grey[800]),
          SizedBox(height: 20),
          Text('Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart, size: 80, color: Colors.grey[800]),
          SizedBox(height: 20),
          Text('My Cart', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}



class AdsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.campaign, size: 80, color: Colors.grey[800]),
          SizedBox(height: 20),
          Text('My Ads', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class AboutPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info, size: 80, color: Colors.grey[800]),
          SizedBox(height: 20),
          Text('About Us', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class ContactPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.call, size: 80, color: Colors.grey[400]),
          SizedBox(height: 20),
          Text('Contact Us', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class HelpPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.help, size: 80, color: Colors.grey[800]),
          SizedBox(height: 20),
          Text('Help', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class TermsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_books, size: 80, color: Colors.grey[800]),
          SizedBox(height: 20),
          Text('Terms & Conditions', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class TraderPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.supervisor_account, size: 80, color: Colors.grey[800]),
          SizedBox(height: 20),
          Text('Join as Trader', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}