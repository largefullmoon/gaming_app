import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/NavBar.dart';
import 'package:gaming_app/confirmaddress.dart';
import '../../services/auth_service.dart';
import '../../services/cart_service.dart' as services;
import '../../screens/checkout_screen.dart';
import '../../utils/image_utils.dart';
import '../../l10n/app_localizations.dart';

// Define local cart models that match the UI structure
class CartOrder {
  final String orderId;
  final String date;
  final CartSeller seller;
  final List<CartItem> items;

  CartOrder({
    required this.orderId,
    required this.date,
    required this.seller,
    required this.items,
  });

  double get total => items.fold(0.0, (sum, item) => sum + (item.currentPrice * item.quantity));
}

class CartSeller {
  final String name;
  final double rating;

  CartSeller({required this.name, required this.rating});
}

class CartItem {
  final String id;
  final String name;
  final String image;
  final bool isShipping;
  final int quantity;
  final double originalPrice;
  final double currentPrice;
  final double? discount;

  CartItem({
    required this.id,
    required this.name,
    required this.image,
    required this.isShipping,
    required this.quantity,
    required this.originalPrice,
    required this.currentPrice,
    this.discount,
  });

  bool get isPickup => !isShipping;
}

class MyCartPage extends StatefulWidget {
  const MyCartPage({Key? key}) : super(key: key);

  @override
  _MyCartPageState createState() => _MyCartPageState();
}

class _MyCartPageState extends State<MyCartPage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = true;
  List<CartOrder> orders = []; // Static orders for fallback

  @override
  void initState() {
    super.initState();
    // Load cart data after the first frame to avoid build-time Provider access
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadCartData());
  }

  Future<void> _loadCartData() async {
    try {
      setState(() => _isLoading = true);
      
      // Load cart from backend if user is authenticated
      final authService = Provider.of<AuthService>(context, listen: false);
      if (authService.isAuthenticated) {
        try {
          final cartService = Provider.of<services.CartService>(context, listen: false);
          await cartService.loadCart();
        } catch (e) {
          final loc = AppLocalizations.of(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${loc?.failedToLoadCart ?? 'Failed to load cart'}: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } else {
        final loc = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc?.pleaseLogInToViewCart ?? 'Please log in to view your cart'),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.pushReplacementNamed(context, '/signin');
        return;
      }
      
    } catch (e) {
      // Handle errors
    } finally {
      setState(() => _isLoading = false);
    }
  }

  double _unitPriceAfterDiscount(double unit, double? discountPct) {
    if (discountPct == null) return unit;
    return unit * (1 - discountPct / 100);
  }

  // Convert CartService data to UI format
  List<CartOrder> _convertCartServiceToUI(List<dynamic> serviceOrders, AppLocalizations loc) {
    return serviceOrders.map((serviceOrder) {
      if (serviceOrder is services.CartOrder) {
        return CartOrder(
          orderId: serviceOrder.orderId,
          date: DateTime.now().toString().split(' ')[0],
          seller: CartSeller(
            name: serviceOrder.seller.name,
            rating: serviceOrder.seller.rating,
          ),
          items: serviceOrder.items.map((serviceItem) {
            final unit = serviceItem.price;
            final disc = serviceItem.discount;
            return CartItem(
              id: serviceItem.id,
              name: serviceItem.name,
              image: serviceItem.image.trim().isNotEmpty ? serviceItem.image : 'assets/images/gm1.png',
              isShipping: serviceItem.type != 'Pickup',
              quantity: serviceItem.quantity,
              originalPrice: unit,
              currentPrice: _unitPriceAfterDiscount(unit, disc),
              discount: disc,
            );
          }).toList(),
        );
      } else {
        return CartOrder(
          orderId: serviceOrder.orderId ?? 'UNKNOWN',
          date: DateTime.now().toString().split(' ')[0],
          seller: CartSeller(
            name: serviceOrder.seller?.name ?? loc.unknownStore,
            rating: (serviceOrder.seller?.rating ?? 4.0).toDouble(),
          ),
          items: (serviceOrder.items as List<dynamic>?)?.map((serviceItem) {
            final unit = (serviceItem.price ?? 0).toDouble();
            final disc = serviceItem.discount?.toDouble();
            return CartItem(
              id: serviceItem.id ?? 'unknown-id',
              name: serviceItem.name ?? loc.unknownItem,
              image: serviceItem.image ?? 'assets/images/gm1.png',
              isShipping: serviceItem.type != 'Pickup',
              quantity: serviceItem.quantity ?? 1,
              originalPrice: unit,
              currentPrice: _unitPriceAfterDiscount(unit, disc),
              discount: disc,
            );
          }).toList() ?? [],
        );
      }
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: NavBar(
        currentRoute: 'cart',
      ),
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        foregroundColor: theme.appBarTheme.foregroundColor ?? theme.iconTheme.color,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: theme.iconTheme.color),
          onPressed: () {
            _scaffoldKey.currentState?.openDrawer();
          },
        ),
        title: Text(
          loc.myCart,
          style: TextStyle(
            color: theme.textTheme.titleLarge?.color,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        margin: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : Colors.grey).withOpacity(isDark ? 0.3 : 0.1),
              spreadRadius: 1,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Consumer<services.CartService>(
          builder: (context, cartService, child) {
            if (_isLoading || cartService.isLoading) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(color: theme.primaryColor),
                ),
              );
            }

            if (cartService.errorMessage != null) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 60, color: theme.colorScheme.error),
                      SizedBox(height: 16),
                      Text(
                        loc.errorLoadingCart,
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: theme.textTheme.titleLarge?.color),
                      ),
                      SizedBox(height: 8),
                      Text(
                        cartService.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: theme.textTheme.bodyMedium?.color),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadCartData,
                        child: Text(loc.retry),
                      ),
                    ],
                  ),
                ),
              );
            }

            final orders = _convertCartServiceToUI(cartService.cartOrders, loc);

            return SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        loc.ordersCount.replaceAll('{count}', '${orders.length}'),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: theme.textTheme.titleLarge?.color,
                        ),
                      ),
                      SizedBox(width: 10),
                      Text(
                        loc.itemsCount.replaceAll('{count}', '${cartService.totalItems}'),
                        style: TextStyle(
                          fontSize: 14,
                          color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20),

                  if (orders.isEmpty)
                    _buildEmptyCart(theme, loc, isDark)
                  else
                    ...orders.map((order) => _buildOrderCard(order, theme, loc, isDark)).toList(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyCart(ThemeData theme, AppLocalizations loc, bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(height: 40),
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: theme.iconTheme.color?.withOpacity(0.5),
          ),
          SizedBox(height: 20),
          Text(
            loc.emptyCart,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
          SizedBox(height: 10),
          Text(
            loc.addSomeItemsToGetStarted,
            style: TextStyle(
              fontSize: 16,
              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
            ),
          ),
          SizedBox(height: 30),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF65F6F), Color(0xFFF78164)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
              child: Text(
                loc.continueShopping,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildOrderCard(CartOrder order, ThemeData theme, AppLocalizations loc, bool isDark) {
    return Container(
      margin: EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.grey).withOpacity(isDark ? 0.3 : 0.1),
            spreadRadius: 1,
            blurRadius: 8,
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
                  '${loc.orderIdLabel} : ${order.orderId}',
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                  ),
                ),
                Text(
                  order.date,
                  style: TextStyle(
                    fontSize: 14,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Row(
              children: [
                CircleAvatar(
                  radius: 15,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  child: Image.asset(
                    'assets/images/idimage.png',
                    width: 18,
                    height: 18,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.person, color: theme.iconTheme.color, size: 16);
                    },
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  order.seller.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.star, size: 16, color: Colors.orange),
                SizedBox(width: 2),
                Text(
                  order.seller.rating.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                  ),
                ),
                Spacer(),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: theme.iconTheme.color?.withOpacity(0.7)),
                  onPressed: () => _removeOrder(order),
                ),
              ],
            ),
            SizedBox(height: 16),
            ...order.items.map((item) => _buildCartItem(item, order, theme, loc)),
            SizedBox(height: 16),
            _buildCheckoutButton(theme, loc),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(CartItem item, CartOrder order, ThemeData theme, AppLocalizations loc) {
    final rawImg = item.image.trim();
    final safeImg = (rawImg.isEmpty ||
            rawImg.toLowerCase() == 'null' ||
            rawImg.toLowerCase() == 'undefined')
        ? 'assets/images/gm1.png'
        : rawImg;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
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
                safeImg,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorWidget: Image.asset(
                  'assets/images/gm1.png',
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      item.isPickup ? Icons.store : Icons.local_shipping,
                      size: 14,
                      color: item.isPickup ? Colors.green : Colors.blue,
                    ),
                    SizedBox(width: 4),
                    Text(
                      item.isPickup ? loc.pickup : loc.shipping,
                      style: TextStyle(
                        fontSize: 12,
                        color: item.isPickup ? Colors.green : Colors.blue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          InkWell(
                            onTap: () => _decreaseQuantity(order, item),
                            child: Container(
                              padding: EdgeInsets.all(6),
                              child: Icon(Icons.remove, size: 16, color: theme.iconTheme.color),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: Text(
                              item.quantity.toString(),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: theme.textTheme.bodyLarge?.color,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _increaseQuantity(order, item),
                            child: Container(
                              padding: EdgeInsets.all(6),
                              child: Icon(Icons.add, size: 16, color: theme.iconTheme.color),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (item.discount != null)
                          Text(
                            '\$${item.originalPrice.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        Text(
                          '\$${item.currentPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close, color: theme.iconTheme.color?.withOpacity(0.7), size: 18),
            onPressed: () => _removeItem(order, item),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton(ThemeData theme, AppLocalizations loc) {
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF65F6F), Color(0xFFF78164)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ElevatedButton(
        onPressed: () {
          final cartService = Provider.of<services.CartService>(context, listen: false);
          if (cartService.cartOrders.isNotEmpty) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => CheckoutScreen()),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ConfirmAddressPage()),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          loc.checkout,
          style: TextStyle(
            color: theme.colorScheme.onPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _removeOrder(CartOrder order) {
    setState(() {
      orders.remove(order);
    });
  }

  void _removeItem(CartOrder order, CartItem item) async {
    final loc = AppLocalizations.of(context)!;
    try {
      final cartService = Provider.of<services.CartService>(context, listen: false);
      final success = await cartService.removeCartItem(item.id);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.itemRemovedFromCart),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cartService.errorMessage ?? loc.failedToRemoveItem),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${loc.errorRemovingItem}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _increaseQuantity(CartOrder order, CartItem item) async {
    final loc = AppLocalizations.of(context)!;
    try {
      final cartService = Provider.of<services.CartService>(context, listen: false);
      final success = await cartService.updateCartItem(item.id, item.quantity + 1);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.quantityUpdated),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cartService.errorMessage ?? loc.failedToUpdateQuantity),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${loc.errorUpdatingQuantity}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _decreaseQuantity(CartOrder order, CartItem item) async {
    if (item.quantity <= 1) {
      _removeItem(order, item);
      return;
    }
    final loc = AppLocalizations.of(context)!;
    try {
      final cartService = Provider.of<services.CartService>(context, listen: false);
      final success = await cartService.updateCartItem(item.id, item.quantity - 1);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.quantityUpdated),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(cartService.errorMessage ?? loc.failedToUpdateQuantity),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${loc.errorUpdatingQuantity}: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}