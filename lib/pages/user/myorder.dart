import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/NavBar.dart';
import '../../services/order_service.dart';
import '../../models/app_models.dart';
import '../../utils/image_utils.dart';
import '../../l10n/app_localizations.dart';

void main() {
  runApp(MyApp());
}

// Root widget
class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Orders App',
      home: MyOrdersPage(),
    );
  }
}

class MyOrdersPage extends StatefulWidget {
  @override
  _MyOrdersPageState createState() => _MyOrdersPageState();
}

class _MyOrdersPageState extends State<MyOrdersPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>(); // Add this line

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Load orders when page opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderService>(context, listen: false).loadOrders();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: NavBar(
        currentRoute: 'orders',
      ),
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: theme.iconTheme.color),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: Text(
          loc.myOrders,
          style: TextStyle(
            color: theme.appBarTheme.foregroundColor ?? theme.textTheme.titleLarge?.color,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            color: theme.cardColor,
            child: TabBar(
              controller: _tabController,
              indicatorColor: theme.colorScheme.primary,
              indicatorWeight: 2,
              labelColor: theme.colorScheme.primary,
              unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withOpacity(0.7),
              labelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              tabs: [
                Tab(text: loc.inProgress),
                Tab(text: loc.completed),
                Tab(text: loc.canceled),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildInProgressTab(theme, loc),
                _buildCompletedTab(theme, loc),
                _buildCanceledTab(theme, loc),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInProgressTab(ThemeData theme, AppLocalizations loc) {
    return Consumer<OrderService>(
      builder: (context, orderService, child) {
        if (orderService.isLoading) {
          return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
        }

        if (orderService.errorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 60, color: theme.colorScheme.error),
                SizedBox(height: 16),
                Text(loc.errorLoadingOrders, style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
                SizedBox(height: 8),
                Text(orderService.errorMessage!, textAlign: TextAlign.center, style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => orderService.loadOrders(),
                  child: Text(loc.retry),
                ),
              ],
            ),
          );
        }

        final inProgressOrders = orderService.orders
            .where((order) => order.status == 'pending' || order.status == 'processing' || order.status == 'shipped')
            .toList();

        if (inProgressOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_bag_outlined, size: 80, color: theme.iconTheme.color?.withOpacity(0.5)),
                SizedBox(height: 20),
                Text(
                  loc.noOrdersInProgress,
                  style: TextStyle(fontSize: 18, color: theme.textTheme.bodyLarge?.color),
                ),
                SizedBox(height: 10),
                Text(
                  loc.yourActiveOrdersWillAppearHere,
                  style: TextStyle(fontSize: 14, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8)),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: inProgressOrders.length,
          itemBuilder: (context, index) {
            final order = inProgressOrders[index];
            return _buildOrderItemFromService(order, theme, loc);
          },
        );
      },
    );
  }

  Widget _buildCompletedTab(ThemeData theme, AppLocalizations loc) {
    return Consumer<OrderService>(
      builder: (context, orderService, child) {
        if (orderService.isLoading) {
          return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
        }

        final completedOrders = orderService.orders
            .where((order) => order.status == 'completed' || order.status == 'delivered')
            .toList();

        if (completedOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline, size: 80, color: theme.iconTheme.color?.withOpacity(0.5)),
                SizedBox(height: 20),
                Text(
                  loc.noCompletedOrders,
                  style: TextStyle(fontSize: 18, color: theme.textTheme.bodyLarge?.color),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: completedOrders.length,
          itemBuilder: (context, index) {
            final order = completedOrders[index];
            return _buildOrderItemFromService(order, theme, loc);
          },
        );
      },
    );
  }

  Widget _buildCanceledTab(ThemeData theme, AppLocalizations loc) {
    return Consumer<OrderService>(
      builder: (context, orderService, child) {
        if (orderService.isLoading) {
          return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
        }

        final canceledOrders = orderService.orders
            .where((order) => order.status == 'cancelled' || order.status == 'canceled')
            .toList();

        if (canceledOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cancel_outlined, size: 80, color: theme.iconTheme.color?.withOpacity(0.5)),
                SizedBox(height: 20),
                Text(
                  loc.noCanceledOrders,
                  style: TextStyle(fontSize: 18, color: theme.textTheme.bodyLarge?.color),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: EdgeInsets.all(16),
          itemCount: canceledOrders.length,
          itemBuilder: (context, index) {
            final order = canceledOrders[index];
            return _buildOrderItemFromService(order, theme, loc);
          },
        );
      },
    );
  }

  // Build order item from OrderService data
  Widget _buildOrderItemFromService(Order order, ThemeData theme, AppLocalizations loc) {
    String formatDate(DateTime? dateTime) {
      if (dateTime == null) return loc.unknownDate;
      try {
        final localDate = dateTime.toLocal();
        return '${localDate.day}/${localDate.month}/${localDate.year}';
      } catch (e) {
        return loc.invalidDate;
      }
    }

    final displayOrderId = order.orderNumber.isNotEmpty ? order.orderNumber : order.id;
    final detailsOrderId = order.id;

    return _buildOrderItem(
      theme: theme,
      loc: loc,
      orderId: displayOrderId,
      detailsOrderId: detailsOrderId,
      date: formatDate(order.createdAt),
      items: order.items,
      fallbackTitle: order.productName.isNotEmpty ? order.productName : loc.unknownProduct,
      fallbackQuantity: order.quantity,
      fallbackPrice: '${order.totalAmount.toStringAsFixed(2)} SAR',
      fallbackImagePath: (order.productImage != null && order.productImage!.trim().isNotEmpty)
          ? order.productImage!
          : 'assets/images/gm1.png',
    );
  }

  Widget _buildOrderItem({
    required ThemeData theme,
    required AppLocalizations loc,
    required String orderId,
    required String detailsOrderId,
    required String date,
    required List<OrderItem> items,
    required String fallbackTitle,
    required int fallbackQuantity,
    required String fallbackPrice,
    required String fallbackImagePath,
  }) {
    final displayItems = items.isNotEmpty
        ? items
        : [
            OrderItem(
              id: '',
              name: fallbackTitle,
              image: fallbackImagePath,
              quantity: fallbackQuantity,
              price: 0.0,
            ),
          ];

    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(
          '/orderdetail',
          arguments: {
            'orderId': detailsOrderId,
            'displayOrderId': orderId,
          },
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(theme.brightness == Brightness.dark ? 0.3 : 0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${loc.orderIdLabel} : $orderId',
                    style: TextStyle(
                      color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    date,
                    style: TextStyle(
                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              ...displayItems.map((item) {
                final img = item.image.trim().isNotEmpty ? item.image : 'assets/images/gm1.png';
                final name = item.name.trim().isNotEmpty ? item.name : loc.product;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: theme.colorScheme.surfaceContainerHighest,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: ImageUtils.buildImageWidget(
                            img,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${loc.qtyLabel} - ${item.quantity}',
                              style: TextStyle(
                                fontSize: 14,
                                color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),

              SizedBox(height: 4),
              Text(
                fallbackPrice,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}