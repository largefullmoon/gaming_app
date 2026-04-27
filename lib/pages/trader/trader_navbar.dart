import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../l10n/app_localizations.dart';
import 'dart:io';

class TraderNavBar extends StatefulWidget {
  final Function(String)? onMenuItemTap;
  final String currentRoute;

  TraderNavBar({Key? key, this.onMenuItemTap, required this.currentRoute}) : super(key: key);

  @override
  _TraderNavBarState createState() => _TraderNavBarState();
}

class _TraderNavBarState extends State<TraderNavBar> {
  late int selectedIndex;

  static final List<MenuItemData> _menuItems = [
    MenuItemData(Icons.dashboard, "/trader/dashboard"),
    MenuItemData(Icons.inventory_2, "/trader/products"),
    MenuItemData(Icons.shopping_cart, "/trader/orders"),
    MenuItemData(Icons.account_balance_wallet, "/trader/wallet"),
    MenuItemData(Icons.trending_up, "/trader/reports"),
    MenuItemData(Icons.message, "/trader/chat"),
    MenuItemData(Icons.person, "/trader/profile"),
    MenuItemData(Icons.settings, "/trader/settings"),
    MenuItemData(Icons.info, "/about"),
    MenuItemData(Icons.call, "/contact"),
    MenuItemData(Icons.help, "/help"),
    MenuItemData(Icons.library_books, "/terms"),
    MenuItemData(Icons.person_add, "/signup"),
    MenuItemData(Icons.home, "/home"),
    MenuItemData(Icons.logout, "logout"),
  ];

  @override
  void initState() {
    super.initState();
    selectedIndex = _getIndexFromRoute(widget.currentRoute);
  }

  int _getIndexFromRoute(String route) {
    for (int i = 0; i < _menuItems.length; i++) {
      if (_menuItems[i].route == route) return i;
    }
    return 0;
  }

  String _getTitleForRoute(String route) {
    final loc = AppLocalizations.of(context)!;
    switch (route) {
      case '/trader/dashboard': return loc.dashboard;
      case '/trader/products': return loc.ourProducts;
      case '/trader/orders': return loc.traderOrders;
      case '/trader/wallet': return loc.traderWallet;
      case '/trader/reports': return loc.salesReports;
      case '/trader/chat': return loc.traderChat;
      case '/trader/profile': return loc.traderProfile;
      case '/trader/settings': return loc.traderSettings;
      case '/about': return loc.aboutUs;
      case '/contact': return loc.contactUs;
      case '/help': return loc.help;
      case '/terms': return loc.termsAndConditions;
      case '/home': return loc.switchToUser;
      case 'logout': return loc.signOut;
      default: return route;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Drawer(
      width: 250,
      backgroundColor: theme.scaffoldBackgroundColor,
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(color: theme.cardColor),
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
                        user?.name ?? loc.trader.toUpperCase(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user?.email ?? "",
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.iconTheme.color,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 4),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          loc.trader.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          Expanded(
            child: Container(
              color: theme.scaffoldBackgroundColor,
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  SizedBox(height: 10),
                  for (int i = 0; i < 6; i++)
                    _buildMenuItem(
                        _menuItems[i].icon,
                        _getTitleForRoute(_menuItems[i].route),
                        i,
                        _menuItems[i].route,
                    ),
                  Divider(color: theme.dividerColor, thickness: 1),
                  for (int i = 6; i < 9; i++)
                    _buildMenuItem(
                        _menuItems[i].icon,
                        _getTitleForRoute(_menuItems[i].route),
                        i,
                        _menuItems[i].route,
                    ),
                  Divider(color: theme.dividerColor, thickness: 1),
                  for (int i = 9; i < 13; i++)
                    _buildMenuItem(
                        _menuItems[i].icon,
                        _getTitleForRoute(_menuItems[i].route),
                        i,
                        _menuItems[i].route,
                    ),
                  Divider(color: theme.dividerColor, thickness: 1),
                  _buildMenuItem(
                      _menuItems[13].icon,
                      _getTitleForRoute(_menuItems[13].route),
                      13,
                      _menuItems[13].route,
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
    final theme = Theme.of(context);
    bool selected = selectedIndex == index;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: selected ? theme.colorScheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: selected ? theme.colorScheme.onPrimary : theme.iconTheme.color,
        ),
        title: Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: selected ? theme.colorScheme.onPrimary : theme.textTheme.bodyLarge?.color,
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
          } else if (route.startsWith('/trader/')) {
            // Trader routes are handled by TraderLayout
            Navigator.pop(context);
            if (widget.onMenuItemTap != null) {
              widget.onMenuItemTap!(route);
            }
          } else if (route == '/signup') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/signup');
          } else if (route == '/home') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/home');
          } else if (route == '/about') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/about');
          } else if (route == '/contact') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/contact');
          } else if (route == '/terms') {
            Navigator.pop(context);
            Navigator.of(context).pushNamed('/terms');
          } else {
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.dialogBackgroundColor,
          title: Text(loc.signOut, style: theme.textTheme.titleLarge),
          content: Text(
            'Are you sure you want to logout?',
            style: theme.textTheme.bodyLarge,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(loc.cancel),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                try {
                  final authService = Provider.of<AuthService>(context, listen: false);
                  if (context.mounted) {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                        ),
                      ),
                    );
                  }
                  await authService.logout();
                  await Future.delayed(Duration(milliseconds: 500));
                  if (context.mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                  if (context.mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                  await Future.delayed(Duration(milliseconds: 200));
                  if (context.mounted) {
                    Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/', (route) => false);
                  }
                } catch (e) {
                  debugPrint('Error during logout: $e');
                  if (context.mounted && Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  }
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${loc.error}: $e')),
                    );
                  }
                }
                if (widget.onMenuItemTap != null) {
                  widget.onMenuItemTap!('logout');
                }
              },
              child: Text(loc.signOut, style: TextStyle(color: theme.colorScheme.error)),
            ),
          ],
        );
      },
    );
  }
}

class MenuItemData {
  final IconData icon;
  final String route;

  MenuItemData(this.icon, this.route);
}
