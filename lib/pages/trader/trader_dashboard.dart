import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/trader_service.dart';
import '../../l10n/app_localizations.dart';

class TraderDashboard extends StatefulWidget {
  const TraderDashboard({Key? key}) : super(key: key);

  @override
  State<TraderDashboard> createState() => _TraderDashboardState();
}

class _TraderDashboardState extends State<TraderDashboard> {
  String _selectedPeriod = 'month';
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _dashboardData;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final traderService = Provider.of<TraderService>(context, listen: false);
      final dashboard = await traderService.getDashboard(period: _selectedPeriod);
      
      setState(() {
        _dashboardData = {
          'profit': dashboard.stats.balance,
          'orders': dashboard.recentOrders.length,
          'received': 0, // Calculate from completed orders
          'recentActivity': dashboard.recentOrders.take(5).map((order) => {
            'id': order.id,
            'title': order.productName,
            'description': 'Order ${order.orderNumber}',
            'amount': '${order.totalAmount.toStringAsFixed(2)} SAR',
            'status': order.status,
            'timestamp': order.createdAt.toIso8601String(),
          }).toList(),
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
            SizedBox(height: 16),
            Text('${loc.error}: $_error', style: theme.textTheme.bodyLarge),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDashboard,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
              ),
              child: Text(loc.tryAgain),
            ),
          ],
        ),
      );
    }

    final profit = _dashboardData?['profit'] ?? 0.0;
    final orders = _dashboardData?['orders'] ?? 0;
    final received = _dashboardData?['received'] ?? 0;
    final recentActivity = _dashboardData?['recentActivity'] ?? [];

    String periodLabel(String p) {
      switch (p) {
        case 'week': return loc.periodWeek;
        case 'month': return loc.periodMonth;
        case 'quarter': return loc.periodQuarter;
        case 'year': return loc.periodYear;
        default: return p;
      }
    }

    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loc.welcomeBackStore,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      loc.storeActivitySubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.iconTheme.color,
                      ),
                    ),
                  ],
                ),
                DropdownButton<String>(
                  value: _selectedPeriod,
                  items: ['week', 'month', 'quarter', 'year']
                      .map((period) => DropdownMenuItem(
                            value: period,
                            child: Text(periodLabel(period)),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedPeriod = value);
                      _loadDashboard();
                    }
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.attach_money, color: theme.colorScheme.primary, size: 32),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.yourProfit,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        loc.profitReceiveWhenSold,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.iconTheme.color,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      profit.toStringAsFixed(2),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    Text(
                      'SAR',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.iconTheme.color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  loc.numberOfOrders,
                  orders.toString().padLeft(2, '0'),
                  Icons.shopping_bag,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: _buildMetricCard(
                  loc.numberReceived,
                  received.toString().padLeft(2, '0'),
                  Icons.inventory,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.recentActivity,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, '/trader/orders'),
                      child: Text(loc.viewAll),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                if (recentActivity.isEmpty)
                  Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text(
                        loc.noRecentActivity,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.iconTheme.color,
                        ),
                      ),
                    ),
                  )
                else
                  ...recentActivity.map((activity) => _buildActivityItem(activity)).toList(),
              ],
            ),
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: theme.shadowColor.withOpacity(0.1),
                  spreadRadius: 1,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.quickActions,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickAction(
                        loc.addNewProduct,
                        loc.listNewGame,
                        Icons.add_box,
                        () => Navigator.pushNamed(context, '/trader/products/new'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickAction(
                        loc.viewOrders,
                        loc.manageOrders,
                        Icons.shopping_cart,
                        () => Navigator.pushNamed(context, '/trader/orders'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickAction(
                        loc.checkWallet,
                        loc.viewEarnings,
                        Icons.account_balance_wallet,
                        () => Navigator.pushNamed(context, '/trader/wallet'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, IconData icon) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.shadowColor.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: theme.iconTheme.color, size: 24),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(Map<String, dynamic> activity) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    IconData icon;
    Color iconColor;
    Color bgColor;

    switch (activity['status']) {
      case 'completed':
        icon = Icons.inventory;
        iconColor = Colors.blue;
        bgColor = Colors.blue.withOpacity(0.2);
        break;
      case 'pending':
        icon = Icons.shopping_bag;
        iconColor = Colors.green;
        bgColor = Colors.green.withOpacity(0.2);
        break;
      case 'shipped':
        icon = Icons.trending_up;
        iconColor = Colors.purple;
        bgColor = Colors.purple.withOpacity(0.2);
        break;
      default:
        icon = Icons.shopping_bag;
        iconColor = theme.iconTheme.color ?? Colors.grey;
        bgColor = theme.colorScheme.surfaceContainerHighest;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity['title'] ?? loc.activity,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  activity['description'] ?? '',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.iconTheme.color,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                activity['amount'] ?? '',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4),
              Text(
                _formatTime(activity['timestamp']),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.iconTheme.color,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(String title, String subtitle, IconData icon, VoidCallback onTap) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: theme.dividerColor),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: theme.colorScheme.primary, size: 20),
            ),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.iconTheme.color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(String? timestamp) {
    final loc = AppLocalizations.of(context)!;
    if (timestamp == null) return loc.justNow;
    try {
      final date = DateTime.parse(timestamp);
      final now = DateTime.now();
      final diff = now.difference(date);

      if (diff.inDays > 0) {
        return loc.timeDaysAgo(diff.inDays.toString());
      } else if (diff.inHours > 0) {
        return loc.timeHoursAgo(diff.inHours.toString());
      } else if (diff.inMinutes > 0) {
        return loc.timeMinutesAgo(diff.inMinutes.toString());
      }
      return loc.justNow;
    } catch (e) {
      return loc.justNow;
    }
  }
}
