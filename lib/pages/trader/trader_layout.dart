import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/trader_service.dart';
import '../../services/notification_service.dart';
import '../../services/theme_service.dart';
import '../../services/language_service.dart';
import '../../l10n/app_localizations.dart';
import 'trader_navbar.dart';
import 'trader_dashboard.dart';
import 'trader_products.dart';
import 'trader_orders.dart';
import 'trader_wallet.dart';
import 'trader_chat.dart';
import 'trader_notifications.dart';
import 'trader_settings.dart';
import 'trader_profile.dart';
import 'sales_reports.dart';

class TraderLayout extends StatefulWidget {
  final String initialRoute;

  const TraderLayout({
    Key? key,
    this.initialRoute = '/trader/dashboard',
  }) : super(key: key);

  @override
  State<TraderLayout> createState() => _TraderLayoutState();
}

class _TraderLayoutState extends State<TraderLayout> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;

  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      icon: Icons.dashboard,
      label: 'Dashboard',
      route: '/trader/dashboard',
    ),
    NavigationItem(
      icon: Icons.inventory_2,
      label: 'Our Products',
      route: '/trader/products',
    ),
    NavigationItem(
      icon: Icons.shopping_cart,
      label: 'Orders',
      route: '/trader/orders',
    ),
    NavigationItem(
      icon: Icons.account_balance_wallet,
      label: 'Wallet',
      route: '/trader/wallet',
    ),
    NavigationItem(
      icon: Icons.trending_up,
      label: 'Sales Reports',
      route: '/trader/reports',
    ),
    NavigationItem(
      icon: Icons.message,
      label: 'Chat',
      route: '/trader/chat',
    ),
    NavigationItem(
      icon: Icons.person,
      label: 'Profile',
      route: '/trader/profile',
    ),
    NavigationItem(
      icon: Icons.settings,
      label: 'Settings',
      route: '/trader/settings',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = _navigationItems.indexWhere(
      (item) => item.route == widget.initialRoute,
    );
    if (_currentIndex == -1) _currentIndex = 0;

    // Load trader data
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final traderService = Provider.of<TraderService>(context, listen: false);
      final notificationService = Provider.of<NotificationService>(context, listen: false);
      
      try {
        await traderService.getDashboard();
      } catch (e) {
        print('Error loading dashboard: $e');
      }
      
      try {
        await notificationService.loadNotifications();
      } catch (e) {
        print('Error loading notifications: $e');
      }
    });
  }

  Widget _getCurrentScreen() {
    switch (_navigationItems[_currentIndex].route) {
      case '/trader/dashboard':
        return TraderDashboard();
      case '/trader/products':
        return TraderProducts();
      case '/trader/orders':
        return TraderOrders();
      case '/trader/wallet':
        return TraderWallet();
      case '/trader/reports':
        return SalesReports();
      case '/trader/chat':
        return TraderChat();
      case '/trader/profile':
        return TraderProfile();
      case '/trader/settings':
        return TraderSettings();
      default:
        return TraderDashboard();
    }
  }

  String _getLocalizedTitle(String route) {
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
      default: return loc.dashboard;
    }
  }

  void _showLanguageDialog() {
    final theme = Theme.of(context);
    final languageService = Provider.of<LanguageService>(context, listen: false);
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: theme.dialogBackgroundColor,
          title: Text(
            'Select Language',
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.textTheme.titleLarge?.color,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('العربية (Arabic)', style: theme.textTheme.bodyLarge),
                onTap: () async {
                  Navigator.of(dialogContext).pop();
                  await languageService.setLanguage(const Locale('ar'));
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(AppLocalizations.of(context)!.arabic)),
                    );
                  }
                },
              ),
              ListTile(
                title: Text('English', style: theme.textTheme.bodyLarge),
                onTap: () async {
                  Navigator.of(dialogContext).pop();
                  await languageService.setLanguage(const Locale('en'));
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(AppLocalizations.of(context)!.english)),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: TraderNavBar(
        currentRoute: _navigationItems[_currentIndex].route,
        onMenuItemTap: (route) {
          final index = _navigationItems.indexWhere((item) => item.route == route);
          if (index != -1) {
            setState(() {
              _currentIndex = index;
            });
          }
        },
      ),
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.iconTheme.color,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: theme.iconTheme.color),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(
          _getLocalizedTitle(_navigationItems[_currentIndex].route),
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.iconTheme.color,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
        actions: [
          Consumer<LanguageService>(
            builder: (context, languageService, _) {
              final langCode = languageService.locale.languageCode.toUpperCase();
              return GestureDetector(
                onTap: _showLanguageDialog,
                child: Container(
                  margin: EdgeInsets.only(right: 4),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      langCode,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.iconTheme.color,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          Consumer<ThemeService>(
            builder: (context, themeService, _) {
              return GestureDetector(
                onTap: () => themeService.toggleTheme(),
                child: Container(
                  margin: EdgeInsets.only(right: 4),
                  child: CircleAvatar(
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    radius: 16,
                    child: Icon(
                      themeService.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                      color: themeService.isDarkMode ? Colors.amber : theme.iconTheme.color,
                      size: 18,
                    ),
                  ),
                ),
              );
            },
          ),
          Consumer<NotificationService>(
            builder: (context, notificationService, child) {
              final unreadCount = notificationService.notifications
                  .where((n) => !n.isRead)
                  .length;
              return Stack(
                children: [
                  IconButton(
                    icon: Icon(Icons.notifications, color: theme.iconTheme.color),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TraderNotifications(),
                        ),
                      );
                    },
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.error,
                          shape: BoxShape.circle,
                        ),
                        constraints: BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          unreadCount > 99 ? '99+' : unreadCount.toString(),
                          style: TextStyle(
                            color: theme.colorScheme.onError,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          MediaQuery.of(context).size.width > 800
              ? Container(
                  width: 250,
                  color: theme.cardColor,
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Text(
                              loc.appName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(color: theme.dividerColor),
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          children: _navigationItems.map((item) {
                            final isSelected = _navigationItems.indexOf(item) == _currentIndex;
                            return ListTile(
                              leading: Icon(
                                item.icon,
                                color: isSelected ? theme.colorScheme.primary : theme.iconTheme.color,
                              ),
                              title: Text(
                                _getLocalizedTitle(item.route),
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: isSelected ? theme.colorScheme.primary : theme.textTheme.bodyLarge?.color,
                                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                ),
                              ),
                              selected: isSelected,
                              selectedTileColor: theme.colorScheme.primary.withOpacity(0.1),
                              onTap: () {
                                setState(() {
                                  _currentIndex = _navigationItems.indexOf(item);
                                });
                              },
                            );
                          }).toList(),
                        ),
                      ),
                      Divider(color: theme.dividerColor),
                      ListTile(
                        leading: Icon(Icons.logout, color: theme.iconTheme.color),
                        title: Text(
                          loc.signOut,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: theme.iconTheme.color,
                          ),
                        ),
                        onTap: () async {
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
                        },
                      ),
                    ],
                  ),
                )
              : SizedBox.shrink(),
          Expanded(
            child: _getCurrentScreen(),
          ),
        ],
      ),
      bottomNavigationBar: MediaQuery.of(context).size.width <= 800
          ? BottomNavigationBar(
              currentIndex: _currentIndex < 5 ? _currentIndex : 0,
              type: BottomNavigationBarType.fixed,
              backgroundColor: theme.cardColor,
              selectedItemColor: theme.colorScheme.primary,
              unselectedItemColor: theme.iconTheme.color?.withOpacity(0.7),
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              items: _navigationItems.take(5).map((item) {
                return BottomNavigationBarItem(
                  icon: Icon(item.icon),
                  label: _getLocalizedTitle(item.route),
                );
              }).toList(),
            )
          : null,
    );
  }
}

class NavigationItem {
  final IconData icon;
  final String label;
  final String route;

  NavigationItem({
    required this.icon,
    required this.label,
    required this.route,
  });
}
