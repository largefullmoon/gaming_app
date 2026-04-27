import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'l10n/app_localizations.dart';
import 'utils/theme_utils.dart';

class IconNavBar extends StatefulWidget {
  final Function(String)? onMenuItemTap;
  final String currentRoute;
  IconNavBar({Key? key, this.onMenuItemTap, required this.currentRoute}) : super(key: key);

  @override
  _IconNavBarState createState() => _IconNavBarState();
}

class _IconNavBarState extends State<IconNavBar> {
  // Route order must match the menuItems list in build() (Join as trader hidden for now)
  static const List<String> _routeOrder = [
    'home', 'orders', 'favorites', 'messages', 'profile', 'cart', 'wallet',
    'ads', 'about', 'contact', 'help', 'terms',
  ];

  late int selectedIndex;
  @override
  void initState() {
    super.initState();
    selectedIndex = _getIndexFromRoute(widget.currentRoute);
  }
  int _getIndexFromRoute(String route) {
    final i = _routeOrder.indexOf(route);
    return i >= 0 ? i : 0; // default to home if not found
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    
    // Menu items with routes - updated to match your original items
    final List<MenuItemData> menuItems = [
      MenuItemData(Icons.home, localizations.home, "home"),
      MenuItemData(Icons.shopping_bag, localizations.myOrders, "orders"),
      MenuItemData(Icons.favorite, localizations.favorites, "favorites"),
      MenuItemData(Icons.mail, localizations.messages, "messages"),
      MenuItemData(Icons.person, localizations.profile, "profile"),
      MenuItemData(Icons.shopping_cart, localizations.myCart, "cart"),
      MenuItemData(Icons.account_balance_wallet, localizations.wallet, "wallet"),
      MenuItemData(Icons.campaign, localizations.myAds, "ads"),
      MenuItemData(Icons.info, localizations.aboutUs, "about"),
      MenuItemData(Icons.call, localizations.contactUs, "contact"),
      MenuItemData(Icons.help, localizations.translate('help') ?? 'Help', "help"),
      MenuItemData(Icons.library_books, localizations.termsAndConditions, "terms"),
      // Join as trader - hidden for now
    ];
    
    return Drawer(
      width: 80,
      backgroundColor: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          SizedBox(height: 20),

          // Profile Section
          GestureDetector(
            onTap: () {

            },
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.8),
                  width: 3,
                ),
                image: DecorationImage(
                  image: AssetImage('assets/images/idimage.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),

          SizedBox(height: 30),

          // Navigation Items
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  for (int i = 0; i < menuItems.length; i++)
                    _buildNavItem(
                      menuItems[i].icon,
                      menuItems[i].title,
                      i,
                      menuItems[i].route,
                    ),
                ],
              ),
            ),
          ),

          // Logout Button at bottom
          Padding(
            padding: EdgeInsets.only(bottom: 20),
            child: GestureDetector(
              onTap: () {
                _showLogoutDialog(context);
              },
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  color: theme.colorScheme.error.withOpacity(0.8),
                ),
                child: Icon(
                  Icons.logout,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );


  }

  Widget _buildNavItem(IconData icon, String tooltip, int index, String route) {
    final theme = Theme.of(context);
    bool isSelected = selectedIndex == index;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Tooltip(
        message: tooltip,
        preferBelow: false,
        verticalOffset: 20,
        child: GestureDetector(
          onTap: () {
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
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/about');

            }
            else if (route == 'ads') {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/myads');

            }
            else if (route == 'favorites') {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/favorite');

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
          child: AnimatedContainer(
            duration: Duration(milliseconds: 200),
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              color: isSelected
                  ? AppTheme.primaryColor
                  : theme.cardColor,
            ),
            child: Icon(
              icon,
              color: isSelected ? Colors.white : theme.iconTheme.color,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.cardColor,
          title: Text(
            localizations.signOut,
            style: TextStyle(color: theme.textTheme.titleLarge?.color),
          ),
          content: Text(
            localizations.translate('logout_confirmation') ?? 'Are you sure you want to logout?',
            style: TextStyle(color: theme.textTheme.bodyMedium?.color),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                localizations.cancel,
                style: TextStyle(color: theme.textTheme.bodyMedium?.color),
              ),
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
                      SnackBar(content: Text('${localizations.translate('error_logging_out') ?? 'Error logging out'}: $e')),
                    );
                  }
                }
                
                if (widget.onMenuItemTap != null) {
                  widget.onMenuItemTap!('logout');
                }
              },
              child: Text(
                localizations.signOut,
                style: TextStyle(color: theme.colorScheme.error),
              ),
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

// Updated MainScreen to use vertical sidebar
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

      drawer: IconNavBar(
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

