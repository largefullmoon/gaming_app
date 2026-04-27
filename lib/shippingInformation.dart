import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gaming_app/l10n/app_localizations.dart';
import 'services/order_service.dart';
import 'services/auth_service.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shipping Information',
      home: ShippingInformationPage(),
    );
  }
}

class ShippingInformationPage extends StatefulWidget {
  @override
  _ShippingInformationPageState createState() => _ShippingInformationPageState();
}

class _ShippingInformationPageState extends State<ShippingInformationPage> {
  String selectedPaymentMethod = 'tabby';
  TextEditingController cardNumberController = TextEditingController(text: '1234 5678 9101 3456');
  TextEditingController zipCodeController = TextEditingController(text: 'MMYY');
  TextEditingController securityCodeController = TextEditingController(text: '• • •');
  TextEditingController couponController = TextEditingController(text: 'XRTMAS70');

  // Order items list
  List<Map<String, dynamic>> orderItems = [
    {
      'id': 1,
      'title': 'COD4 - Call of Duty 4 - Ps5',
      'quantity': 4,
      'price': 245.78,
      'image': 'assets/images/game.jpg'
    },
    {
      'id': 2,
      'title': 'FH5 - Forza Horizon 5',
      'quantity': 4,
      'price': 245.78,
      'image': 'assets/images/game.jpg'
    },
  ];

  Future<void> _placeOrder() async {
    try {
      // Check if user is authenticated
      final authService = Provider.of<AuthService>(context, listen: false);
      if (!authService.isAuthenticated) {
        final loc = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.pleaseLogInToPlaceOrder),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        Navigator.pushReplacementNamed(context, '/signin');
        return;
      }

      // Show loading
      final loc = AppLocalizations.of(context)!;
      final theme = Theme.of(context);
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Center(
          child: Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: theme.colorScheme.primary),
                SizedBox(height: 16),
                Text(loc.placingYourOrder, style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
              ],
            ),
          ),
        ),
      );

      // Place the order
      final orderService = Provider.of<OrderService>(context, listen: false);
      final success = await orderService.createOrder(
        shippingAddress: 'Address from confirm page', // Should be passed from previous page
        paymentMethod: selectedPaymentMethod,
        notes: 'Order placed from mobile app',
      );

      Navigator.pop(context); // Close loading dialog

      if (success) {
        Navigator.of(context).pushReplacementNamed('/success');
      } else {
        final loc = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(orderService.errorMessage ?? loc.failedToPlaceOrder),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      Navigator.pop(context); // Close loading dialog if it's open
      final loc = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${loc.errorPlacingOrder}: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.iconTheme.color,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          loc.shippingInformation,
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.iconTheme.color,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(context, theme, loc, title: loc.receivingMethod, child: _buildReceivingMethodCard(theme, loc)),
            _buildSection(context, theme, loc, title: loc.paymentMethod, child: _buildPaymentMethodCard(theme, loc)),
            _buildSection(context, theme, loc, title: loc.orderReview, subtitle: '${orderItems.length} ${loc.itemsInCart}', child: _buildOrderReviewCard(theme, loc)),
            _buildSection(context, theme, loc, title: loc.discountCodes, child: _buildDiscountCodesCard(theme, loc)),
            _buildSection(context, theme, loc, title: loc.billingSummary, child: _buildBillingSummaryCard(theme, loc)),
            SizedBox(height: 20),
            _buildPrivacyPolicySection(theme, loc),
            SizedBox(height: 20),
            _buildConfirmButton(theme, loc),
            SizedBox(height: 10),
            _buildSecurityBadge(theme, loc),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, ThemeData theme, AppLocalizations loc, {required String title, String? subtitle, required Widget child}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.titleLarge?.color,
                ),
              ),
              Spacer(),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildReceivingMethodCard(ThemeData theme, AppLocalizations loc) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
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
              children: [
                Icon(Icons.home_outlined, color: theme.colorScheme.primary, size: 20),
                SizedBox(width: 8),
                Text(
                  loc.home,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Spacer(),
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).pushNamed('/checkout');
                  },
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, color: theme.colorScheme.primary, size: 16),
                      SizedBox(width: 4),
                      Text(
                        loc.edit,
                        style: TextStyle(color: theme.colorScheme.primary, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            _buildAddressField(theme, loc, '${loc.nameLabel} :', 'Darlene Robertson'),
            _buildAddressField(theme, loc, '${loc.phoneNumberLabel} :', '(808) 555-0111'),
            _buildAddressField(theme, loc, loc.region, 'Riyadh'),
            _buildAddressField(theme, loc, loc.city, 'Saudi arabia'),
            _buildAddressField(theme, loc, loc.buildingNumber, '13'),
            _buildAddressField(theme, loc, loc.street, 'King Abdulaziz Branch Road, Al Mursalat', isLast: true),
          ],
        ),
      ),
    );
  }

  Widget _buildAddressField(ThemeData theme, AppLocalizations loc, String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8)),
          ),
          SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 14, color: theme.textTheme.bodyLarge?.color),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(ThemeData theme, AppLocalizations loc) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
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
            _buildTextField(theme, loc, loc.cardNumber, cardNumberController, hasCheckmark: true),
            SizedBox(height: 16),
            _buildTextField(theme, loc, loc.zipPostalCode, zipCodeController),
            SizedBox(height: 16),
            _buildTextField(theme, loc, loc.cardSecurityCode, securityCodeController),
            SizedBox(height: 20),
            _buildPaymentOption(theme, loc, 'tabby', loc.installmentServiceFrom, 'tabby'),
            SizedBox(height: 12),
            _buildPaymentOption(theme, loc, 'tamara', loc.installmentServiceFrom, 'تـمـارا'),
            SizedBox(height: 16),
            GestureDetector(
              onTap: () {},
              child: Text(
                loc.whatIsThis,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontSize: 14,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
            SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer.withOpacity(0.3),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.colorScheme.error.withOpacity(0.5)),
              ),
              child: Row(
                children: [
                  Icon(Icons.security, color: theme.colorScheme.error, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      loc.paymentSecurityNotice,
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.onErrorContainer,
                      ),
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

  Widget _buildTextField(ThemeData theme, AppLocalizations loc, String label, TextEditingController controller, {bool hasCheckmark = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8)),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: theme.dividerColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: controller,
            style: TextStyle(color: theme.textTheme.bodyLarge?.color),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              suffixIcon: hasCheckmark
                  ? Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 20)
                  : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentOption(ThemeData theme, AppLocalizations loc, String value, String prefix, String service) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPaymentMethod = value;
        });
      },
      child: Row(
        children: [
          Radio<String>(
            value: value,
            groupValue: selectedPaymentMethod,
            onChanged: (String? newValue) {
              setState(() {
                selectedPaymentMethod = newValue!;
              });
            },
            activeColor: theme.colorScheme.primary,
          ),
          Text(
            prefix,
            style: TextStyle(fontSize: 14, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8)),
          ),
          SizedBox(width: 8),
          Text(
            service,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderReviewCard(ThemeData theme, AppLocalizations loc) {
    if (orderItems.isEmpty) {
      return Container(
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.shopping_cart_outlined, size: 48, color: theme.iconTheme.color?.withOpacity(0.5)),
              SizedBox(height: 16),
              Text(
                loc.noItemsInCart,
                style: TextStyle(
                  fontSize: 16,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: orderItems.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> item = entry.value;
            return Column(
              children: [
                _buildOrderItem(
                  theme,
                  loc,
                  item['title'],
                  item['quantity'],
                  item['price'].toDouble(),
                  () => _decreaseQuantity(index),
                  () => _increaseQuantity(index),
                  () => _removeItem(index),
                  item['image'],
                ),
                if (index < orderItems.length - 1) Divider(height: 24, color: theme.dividerColor),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildOrderItem(
      ThemeData theme,
      AppLocalizations loc,
      String title,
      int quantity,
      double price,
      VoidCallback onDecrease,
      VoidCallback onIncrease,
      VoidCallback onRemove,
      String imageUrl,
      ) {
    return Row(
      children: [
        Container(
          width: 70,
          height: 80,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: theme.colorScheme.surfaceContainerHighest,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
             imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: Icon(Icons.videogame_asset, color: theme.iconTheme.color?.withOpacity(0.5), size: 25),
                );
              },
            ),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: onDecrease,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.remove, size: 16, color: theme.iconTheme.color),
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          child: Text(quantity.toString(), style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
                        ),
                        InkWell(
                          onTap: onIncrease,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            child: Icon(Icons.add, size: 16, color: theme.iconTheme.color),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Spacer(),
                  Text(
                    '\$${price.toStringAsFixed(2)}',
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
        ),
        IconButton(
          icon: Icon(Icons.close, size: 20, color: theme.iconTheme.color),
          onPressed: () {
            _showDeleteConfirmDialog(theme, loc, onRemove, title);
          },
        ),
      ],
    );
  }

  // Method to decrease quantity
  void _decreaseQuantity(int index) {
    setState(() {
      if (orderItems[index]['quantity'] > 1) {
        orderItems[index]['quantity']--;
      }
    });
  }

  // Method to increase quantity
  void _increaseQuantity(int index) {
    setState(() {
      orderItems[index]['quantity']++;
    });
  }

  // Method to remove item
  void _removeItem(int index) {
    setState(() {
      orderItems.removeAt(index);
    });
    final loc = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(loc.itemRemovedFromCart),
        backgroundColor: Theme.of(context).colorScheme.primary,
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showDeleteConfirmDialog(ThemeData theme, AppLocalizations loc, VoidCallback onConfirm, String itemName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.dialogBackgroundColor,
          title: Text(loc.removeItem, style: TextStyle(color: theme.textTheme.titleLarge?.color)),
          content: Text(
            loc.removeItemConfirm.replaceAll('{name}', itemName),
            style: TextStyle(color: theme.textTheme.bodyLarge?.color),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(loc.cancel, style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm();
              },
              child: Text(loc.remove, style: TextStyle(color: theme.colorScheme.primary)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDiscountCodesCard(ThemeData theme, AppLocalizations loc) {
    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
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
            Text(
              loc.enterCouponCode,
              style: TextStyle(fontSize: 14, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8)),
            ),
            SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: theme.dividerColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: couponController,
                style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  suffixIcon: Icon(Icons.check_circle, color: theme.colorScheme.primary, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBillingSummaryCard(ThemeData theme, AppLocalizations loc) {
    double subtotal = orderItems.fold(0, (sum, item) => sum + (item['quantity'] * item['price']));
    double discount = subtotal * 0.1;
    double shipping = 0.0;
    double tax = subtotal * 0.05;
    double total = subtotal - discount + shipping + tax;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            _buildBillingRow(theme, loc, loc.subtotal, '\$${subtotal.toStringAsFixed(2)}'),
            _buildBillingRow(theme, loc, loc.discount, '-\$${discount.toStringAsFixed(2)}'),
            _buildBillingRow(theme, loc, loc.shipping, '\$${shipping.toStringAsFixed(2)}'),
            _buildBillingRow(theme, loc, loc.tax, '\$${tax.toStringAsFixed(2)}'),
            Divider(height: 24, color: theme.dividerColor),
            _buildBillingRow(theme, loc, loc.total, '\$${total.toStringAsFixed(2)}', isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildBillingRow(ThemeData theme, AppLocalizations loc, String label, String amount, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w400,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyPolicySection(ThemeData theme, AppLocalizations loc) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: true,
            onChanged: (value) {},
            activeColor: theme.colorScheme.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 12),
              child: RichText(
                text: TextSpan(
                  style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color),
                  children: [
                    TextSpan(text: '${loc.pleaseAcknowledgePrivacyTerms} '),
                    TextSpan(
                      text: loc.privacyTermsPolicy,
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton(ThemeData theme, AppLocalizations loc) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: orderItems.isNotEmpty ? _placeOrder : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
          child: Text(
            orderItems.isNotEmpty ? loc.confirm : loc.cartIsEmpty,
            style: TextStyle(
              color: theme.colorScheme.onPrimary,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityBadge(ThemeData theme, AppLocalizations loc) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 70,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: theme.cardColor,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                'assets/images/img_1.png',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Icon(Icons.videogame_asset, color: theme.iconTheme.color?.withOpacity(0.5), size: 25),
                  );
                },
              ),
            ),
          ),
          SizedBox(width: 4),
          Column(
            children: [
              Text(
                loc.goodGame,
                style: TextStyle(
                  fontSize: 20,
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 4),
              Text(
                loc.securityCheckout,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    cardNumberController.dispose();
    zipCodeController.dispose();
    securityCodeController.dispose();
    couponController.dispose();
    super.dispose();
  }
}