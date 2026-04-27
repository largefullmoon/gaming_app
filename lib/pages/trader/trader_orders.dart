import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/trader_service.dart';
import '../../models/app_models.dart';
import '../../models/ad_model.dart' hide Category, Platform;
import '../../l10n/app_localizations.dart';
import '../../utils/image_utils.dart';
import 'order_detail_modal.dart';

class TraderOrders extends StatefulWidget {
  const TraderOrders({Key? key}) : super(key: key);

  @override
  State<TraderOrders> createState() => _TraderOrdersState();
}

class _TraderOrdersState extends State<TraderOrders> {
  String _selectedTab = 'completed';
  String _filterStatus = 'all';
  String _sortBy = 'date';
  int _currentPage = 1;
  bool _isLoading = false;
  String? _error;
  List<Order> _orders = [];
  PaginatedResponse<Order>? _pagination;
  Order? _selectedOrder;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final traderService = Provider.of<TraderService>(context, listen: false);
      final status = _filterStatus != 'all' ? _filterStatus : null;
      
      final response = await traderService.getOrders(
        page: _currentPage,
        limit: 10,
        status: status,
        sort: _sortBy,
        tab: _selectedTab,
      );

      setState(() {
        if (_currentPage == 1) {
          _orders = response.data;
        } else {
          _orders.addAll(response.data);
        }
        _pagination = response;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateOrderStatus(String orderId, String status) async {
    final loc = AppLocalizations.of(context)!;
    try {
      final traderService = Provider.of<TraderService>(context, listen: false);
      await traderService.updateOrderStatus(orderId, status);
      _loadOrders();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.orderStatusUpdated)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${loc.failedToUpdateOrder}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final completedCount = _orders.where((o) => o.status == 'completed').length;
    final pendingCount = _orders.where((o) => ['pending', 'processing'].contains(o.status)).length;
    final shippingCount = _orders.where((o) => o.status == 'shipping').length;
    final moreCount = _orders.where((o) => !['completed', 'pending', 'processing', 'shipping'].contains(o.status)).length;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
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
                    loc.orders,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    loc.ordersSubtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.iconTheme.color?.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),

            // Tabs
            Container(
              padding: EdgeInsets.all(16),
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
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildTab(context, 'completed', loc.completed, completedCount),
                    SizedBox(width: 12),
                    _buildTab(context, 'pending', loc.pending, pendingCount),
                    SizedBox(width: 12),
                    _buildTab(context, 'shipping', loc.shipping, shippingCount),
                    SizedBox(width: 12),
                    _buildTab(context, 'more', loc.more, moreCount),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16),

            // Orders List
            if (_isLoading)
              Center(child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: theme.colorScheme.primary),
              ))
            else if (_error != null)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    children: [
                      Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
                      SizedBox(height: 16),
                      Text('${loc.error}: $_error', style: theme.textTheme.bodyLarge),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadOrders,
                        child: Text(loc.retry),
                      ),
                    ],
                  ),
                ),
              )
            else if (_orders.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Text(loc.noOrdersFound, style: theme.textTheme.bodyLarge),
                ),
              )
            else
              Column(
                children: [
                  ..._orders.map((order) => _buildOrderCard(context, order)),
                  if (_pagination != null && _pagination!.pagination.hasNextPage)
                    Padding(
                      padding: EdgeInsets.all(16),
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _currentPage++);
                          _loadOrders();
                        },
                        child: Text(loc.loadMore),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, String id, String label, int count) {
    final theme = Theme.of(context);
    final isSelected = _selectedTab == id;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedTab = id;
          _currentPage = 1;
        });
        _loadOrders();
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : theme.cardColor,
          borderRadius: BorderRadius.circular(8),
          border: isSelected ? null : Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: isSelected ? theme.colorScheme.onPrimary : theme.textTheme.bodyMedium?.color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (count > 0) ...[
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isSelected ? theme.colorScheme.onPrimary.withOpacity(0.2) : theme.dividerColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  count.toString(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isSelected ? theme.colorScheme.onPrimary : theme.textTheme.bodyMedium?.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final statusColor = _getStatusColor(context, order.status);
    final imageUrl = order.productImage ?? (order.items.isNotEmpty ? order.items.first.image : '');
    final safeImage = imageUrl.trim().isNotEmpty ? imageUrl : 'assets/images/gm1.png';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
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
      child: InkWell(
        onTap: () {
          setState(() => _selectedOrder = order);
          _showOrderDetails();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Order Image
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: theme.dividerColor,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: ImageUtils.buildImageWidget(
                      safeImage,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                SizedBox(width: 12),
                // Order Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.orderNumber}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        order.buyerName ?? loc.customer,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.iconTheme.color?.withOpacity(0.7),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '${order.totalAmount.toStringAsFixed(2)} SAR',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Status Badge
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${loc.date}: ${_formatDate(order.createdAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.iconTheme.color?.withOpacity(0.7),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.visibility),
                  onPressed: () {
                    setState(() => _selectedOrder = order);
                    _showOrderDetails();
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(BuildContext context, String status) {
    final theme = Theme.of(context);
    switch (status.toLowerCase()) {
      case 'completed':
        return theme.colorScheme.primary;
      case 'pending':
      case 'processing':
        return theme.colorScheme.tertiary;
      case 'shipping':
        return theme.colorScheme.primary.withOpacity(0.8);
      case 'cancelled':
      case 'rejected':
        return theme.colorScheme.error;
      default:
        return theme.iconTheme.color ?? Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showOrderDetails() {
    if (_selectedOrder == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OrderDetailModal(
        order: _selectedOrder!,
        onUpdateStatus: _updateOrderStatus,
      ),
    );
  }
}
