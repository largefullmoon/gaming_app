import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class DynamicSidebar extends StatefulWidget {
  final String currentRoute;
  final bool isExpanded;
  final Function(bool)? onToggleExpanded;

  const DynamicSidebar({
    Key? key,
    required this.currentRoute,
    this.isExpanded = true,
    this.onToggleExpanded,
  }) : super(key: key);

  @override
  State<DynamicSidebar> createState() => _DynamicSidebarState();
}

class _DynamicSidebarState extends State<DynamicSidebar> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _widthAnimation;
  late bool _isExpanded;
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.isExpanded;
    selectedIndex = _getIndexFromRoute(widget.currentRoute);
    
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    
    _widthAnimation = Tween<double>(
      begin: _isExpanded ? 250 : 80,
      end: _isExpanded ? 250 : 80,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (_isExpanded) {
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });

    _widthAnimation = Tween<double>(
      begin: _isExpanded ? 80 : 250,
      end: _isExpanded ? 250 : 80,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    if (_isExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }

    if (widget.onToggleExpanded != null) {
      widget.onToggleExpanded!(_isExpanded);
    }
  }

  int _getIndexFromRoute(String route) {
    for (int i = 0; i < menuItems.length; i++) {
      if (menuItems[i].route == route) return i;
    }
    return 0;
  }

  final List<MenuItemData> menuItems = [
    MenuItemData(Icons.home, "Home", "home"),
    MenuItemData(Icons.shopping_bag, "My Orders", "orders"),
    MenuItemData(Icons.favorite, "My Favorites", "favorites"),
    MenuItemData(Icons.mail, "Messages", "messages"),
    MenuItemData(Icons.person, "Profile", "profile"),
    MenuItemData(Icons.shopping_cart, "My Cart", "cart"),
    MenuItemData(Icons.account_balance_wallet, "My Wallet", "wallet"),
    MenuItemData(Icons.campaign, "My Ads", "ads"),
    MenuItemData(Icons.info, "About Us", "about"),
    MenuItemData(Icons.call, "Contact Us", "contact"),
    MenuItemData(Icons.help, "Help", "help"),
    MenuItemData(Icons.library_books, "Terms & Conditions", "terms"),
    // Join as trader - hidden for now
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _widthAnimation,
      builder: (context, child) {
        return Container(
          width: _widthAnimation.value,
          color: Colors.white,
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _buildMenuItems(),
              ),
              _buildLogoutSection(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Consumer<AuthService>(
        builder: (context, authService, child) {
          final user = authService.currentUser;
          
          return Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_isExpanded) ...[
                    Expanded(
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.grey[200],
                            backgroundImage: user?.avatar != null
                                ? NetworkImage(user!.avatar!)
                                : null,
                            child: user?.avatar == null
                                ? Text(
                                    user?.name.isNotEmpty == true
                                        ? user!.name[0].toUpperCase()
                                        : 'U',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[700],
                                    ),
                                  )
                                : null,
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  user?.name ?? 'Guest User',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  user?.email ?? 'Not logged in',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: user?.avatar != null
                          ? NetworkImage(user!.avatar!)
                          : null,
                      child: user?.avatar == null
                          ? Text(
                              user?.name.isNotEmpty == true
                                  ? user!.name[0].toUpperCase()
                                  : 'U',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[700],
                              ),
                            )
                          : null,
                    ),
                  ],
                  IconButton(
                    icon: Icon(
                      _isExpanded ? Icons.menu_open : Icons.menu,
                      color: Colors.grey[600],
                      size: 20,
                    ),
                    onPressed: _toggleExpanded,
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuItems() {
    return Container(
      color: Colors.white,
      child: ListView(
        padding: EdgeInsets.symmetric(vertical: 8),
        children: [
          // First section
          for (int i = 0; i < 5; i++)
            _buildMenuItem(menuItems[i], i),
          
          if (_isExpanded) Divider(color: Colors.grey[300], thickness: 1),
          
          // Second section
          for (int i = 5; i < 8; i++)
            _buildMenuItem(menuItems[i], i),
          
          if (_isExpanded) Divider(color: Colors.grey[300], thickness: 1),
          
          // Third section
          for (int i = 8; i < menuItems.length; i++)
            _buildMenuItem(menuItems[i], i),
        ],
      ),
    );
  }

  Widget _buildMenuItem(MenuItemData item, int index) {
    bool isSelected = selectedIndex == index;
    
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: _isExpanded ? 12 : 8,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: isSelected ? Color(0xFFF65F6F) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          item.icon,
          color: isSelected ? Colors.white : Colors.grey[700],
          size: 22,
        ),
        title: _isExpanded
            ? Text(
                item.title,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              )
            : null,
        contentPadding: EdgeInsets.symmetric(
          horizontal: _isExpanded ? 20 : 12,
          vertical: _isExpanded ? 4 : 8,
        ),
        minLeadingWidth: _isExpanded ? 24 : 0,
        horizontalTitleGap: _isExpanded ? 16 : 0,
        dense: !_isExpanded,
        onTap: () => _handleMenuTap(item.route, index),
      ),
    );
  }

  Widget _buildLogoutSection() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: InkWell(
        onTap: () => _showLogoutDialog(context),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.red[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.red[200]!),
          ),
          child: Row(
            mainAxisAlignment: _isExpanded ? MainAxisAlignment.start : MainAxisAlignment.center,
            children: [
              Icon(Icons.logout, color: Colors.red[700], size: 20),
              if (_isExpanded) ...[
                SizedBox(width: 12),
                Text(
                  'Log Out',
                  style: TextStyle(
                    color: Colors.red[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _handleMenuTap(String route, int index) {
    setState(() {
      selectedIndex = index;
    });

    Navigator.pop(context); // Close drawer

    switch (route) {
      case 'home':
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
        break;
      case 'orders':
        Navigator.of(context).pushNamed('/order');
        break;
      case 'favorites':
        Navigator.of(context).pushNamed('/favorite');
        break;
      case 'messages':
        Navigator.of(context).pushNamed('/message');
        break;
      case 'profile':
        Navigator.of(context).pushNamed('/profile');
        break;
      case 'cart':
        Navigator.of(context).pushNamed('/cart');
        break;
      case 'wallet':
        Navigator.of(context).pushNamed('/wallet');
        break;
      case 'ads':
        Navigator.of(context).pushNamed('/myads');
        break;
      case 'about':
        Navigator.of(context).pushNamed('/about');
        break;
      case 'contact':
        Navigator.of(context).pushNamed('/contact');
        break;
      case 'help':
        // Handle help
        break;
      case 'terms':
        Navigator.of(context).pushNamed('/terms');
        break;
      case 'trader':
        Navigator.of(context).pushNamed('/trader-signup');
        break;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Logout'),
          content: Text('Are you sure you want to log out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                // Close dialog first
                Navigator.of(context).pop();
                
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
                    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/signin', (route) => false);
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
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text('Log Out', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}

class MenuItemData {
  final IconData icon;
  final String title;
  final String route;

  MenuItemData(this.icon, this.title, this.route);
}