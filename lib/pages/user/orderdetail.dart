import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../utils/storage_utils.dart';
import '../../config/api_config.dart';
import '../../l10n/app_localizations.dart';

class OrderDetailsPage extends StatefulWidget {
  final String? orderId;
  final String? displayOrderId;

  const OrderDetailsPage({
    super.key,
    this.orderId,
    this.displayOrderId,
  });

  @override
  _OrderDetailsPageState createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  Map<String, dynamic>? _orderDetails;
  bool _loading = true;
  String? _error;
  bool _showRatingModal = false;
  int _rating = 0;
  String _review = '';
  Map<String, dynamic>? _existingReview;
  final TextEditingController _reviewController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchOrderDetails();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _fetchOrderDetails() async {
    final orderId = widget.orderId;
    if (orderId == null || orderId.trim().isEmpty) {
      setState(() {
        _error = AppLocalizations.of(context)!.orderIdRequired;
        _loading = false;
      });
      return;
    }

    final token = await StorageUtils.getToken();
    if (token == null) {
      setState(() {
        _error = AppLocalizations.of(context)!.noAuthToken;
        _loading = false;
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await http.get(
      Uri.parse('${ApiConfig.API_BASE_URL}/user/orders/$orderId'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

      final body = response.body.isNotEmpty ? json.decode(response.body) : null;
      
      if (response.statusCode == 200 && body != null) {
        final orderData = body is Map<String, dynamic> ? body : (body as Map).cast<String, dynamic>();
        setState(() {
          _orderDetails = orderData;
        });

        // Check for existing review if order is completed
        if (orderData['status'] == 'completed') {
          try {
            final reviewResponse = await http.get(
              Uri.parse('${ApiConfig.API_BASE_URL}/user/orders/$orderId/review'),
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer $token',
              },
            );

            if (reviewResponse.statusCode == 200) {
              final reviewData = json.decode(reviewResponse.body);
              if (reviewData['review'] != null) {
                setState(() {
                  _existingReview = reviewData['review'] is Map<String, dynamic>
                      ? reviewData['review']
                      : (reviewData['review'] as Map).cast<String, dynamic>();
                });
              }
            }
          } catch (e) {
            // Review doesn't exist yet, that's fine
          }
        }
      } else {
    final msg = (body is Map ? (body['msg'] ?? body['message']) : null)?.toString();
        setState(() {
          _error = msg ?? AppLocalizations.of(context)!.failedToLoadOrderDetails;
        });
      }
    } catch (e) {
      setState(() {
        _error = '${AppLocalizations.of(context)!.failedToLoadOrderDetails}: ${e.toString()}';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return 'N/A';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day} ${_getMonthName(date.month)} ${date.year}, ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'shipped':
      case 'shipping':
        return Colors.blue;
      case 'processing':
        return Colors.orange;
      case 'canceled':
      case 'cancelled':
        return Colors.red;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _getStatusDisplay(String? status) {
    if (status == null || status.isEmpty) return 'Unknown';
    return status[0].toUpperCase() + status.substring(1);
  }

  IconData _getStatusIcon(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'shipped':
      case 'shipping':
        return Icons.local_shipping;
      case 'processing':
        return Icons.access_time;
      default:
        return Icons.info;
    }
  }

  /// Use only when [icon] is a String (filename) for URL; otherwise show fallback icon to avoid String/int type error.
  Widget _platformOrCategoryIconWidget(BuildContext context, dynamic icon, String baseUrl, ThemeData theme) {
    if (icon is String && icon.toString().trim().isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: '$baseUrl$icon',
        width: 16,
        height: 16,
        fit: BoxFit.cover,
        errorWidget: (context, url, error) => Icon(Icons.category, size: 16, color: theme.iconTheme.color),
      );
    }
    return Icon(Icons.category, size: 16, color: theme.iconTheme.color);
  }

  Future<void> _handleConfirmDelivery() async {
    final orderId = _orderDetails?['_id'] ?? _orderDetails?['id'] ?? _orderDetails?['orderId'] ?? widget.orderId;
    if (orderId == null) return;

    final token = await StorageUtils.getToken();
    if (token == null) return;

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/orders/$orderId/confirm-delivery'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final loc = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.deliveryConfirmedSuccess),
            backgroundColor: theme.colorScheme.primary,
          ),
        );

        // Refresh order details
        await _fetchOrderDetails();
        
        // Show review modal after confirmation
        Future.delayed(Duration(milliseconds: 500), () {
          setState(() {
            _showRatingModal = true;
          });
        });
      } else {
        final error = json.decode(response.body);
        final loc = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error['msg'] ?? loc.failedToConfirmDelivery),
            backgroundColor: theme.colorScheme.error,
          ),
        );
      }
    } catch (e) {
      final loc = AppLocalizations.of(context)!;
      final theme = Theme.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${loc.failedToConfirmDelivery}: ${e.toString()}'),
          backgroundColor: theme.colorScheme.error,
        ),
      );
    }
  }

  Future<void> _handleRateOrder() async {
    final loc = AppLocalizations.of(context)!;
    if (_existingReview != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.alreadyReviewed)),
      );
      return;
    }
    
    setState(() {
      _rating = 0;
      _review = '';
      _reviewController.clear();
      _showRatingModal = true;
    });
  }

  Future<void> _handleSubmitRating() async {
    final loc = AppLocalizations.of(context)!;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(loc.pleaseSelectRating)),
      );
      return;
    }
    
    final orderId = _orderDetails?['_id'] ?? _orderDetails?['id'] ?? _orderDetails?['orderId'] ?? widget.orderId;
    if (orderId == null) return;

    final token = await StorageUtils.getToken();
    if (token == null) return;

    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/orders/$orderId/review'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'rating': _rating,
          'comment': _review.trim(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseData = json.decode(response.body);
        final loc = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(loc.reviewSubmittedSuccess),
            backgroundColor: theme.colorScheme.primary,
          ),
        );
        
        setState(() {
          _existingReview = {
            'id': responseData['review_id'],
            'rating': _rating,
            'comment': _review.trim(),
          };
          _showRatingModal = false;
          _rating = 0;
          _review = '';
          _reviewController.clear();
        });
        
        // Refresh order details
        await _fetchOrderDetails();
      } else {
        final error = json.decode(response.body);
        final loc = AppLocalizations.of(context)!;
        final theme = Theme.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error['msg'] ?? loc.failedToSubmitReview),
            backgroundColor: theme.colorScheme.error,
          ),
        );
      }
    } catch (e) {
      final loc = AppLocalizations.of(context)!;
      final theme = Theme.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${loc.failedToSubmitReview}: ${e.toString()}'),
          backgroundColor: theme.colorScheme.error,
        ),
      );
    }
  }

  Widget _buildMainScaffold() {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    if (_loading) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: theme.appBarTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            loc.orderDetails,
            style: TextStyle(color: theme.textTheme.titleLarge?.color, fontSize: 18, fontWeight: FontWeight.w500),
          ),
          centerTitle: true,
        ),
        body: Center(child: CircularProgressIndicator(color: theme.colorScheme.primary)),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: theme.appBarTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            loc.orderDetails,
            style: TextStyle(color: theme.textTheme.titleLarge?.color, fontSize: 18, fontWeight: FontWeight.w500),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
                SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(loc.goBack),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_orderDetails == null) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: theme.appBarTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            loc.orderDetails,
            style: TextStyle(color: theme.textTheme.titleLarge?.color, fontSize: 18, fontWeight: FontWeight.w500),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(loc.orderNotFound, style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(loc.goBack),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final status = _orderDetails!['status'] ?? 'pending';
    final shippingCost = (_orderDetails!['shipping_cost'] ?? 0).toDouble();
    final rawTotal = (_orderDetails!['total'] ?? _orderDetails!['total_amount'] ?? 0).toDouble();
    final subtotal = _orderDetails!['subtotal'] != null
        ? (_orderDetails!['subtotal'] as num).toDouble()
        : (rawTotal - shippingCost);
    final platformFee = (_orderDetails!['platform_fee_amount'] ?? 0).toDouble();
    final vatPct = (_orderDetails!['vat_percentage'] != null)
        ? (_orderDetails!['vat_percentage'] as num).toDouble()
        : 15.0;
    final vatAmount = _orderDetails!['vat_amount'] != null
        ? (_orderDetails!['vat_amount'] as num).toDouble()
        : (subtotal * vatPct / 100);
    final buyerTotal = rawTotal > 0 ? rawTotal : (subtotal + shippingCost);
    final items = (_orderDetails!['items'] as List?) ?? [];
    final statusColor = _getStatusColor(status);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          loc.orderDetails,
          style: TextStyle(color: theme.textTheme.titleLarge?.color, fontSize: 18, fontWeight: FontWeight.w500),
        ),
        centerTitle: true,
        actions: [
          if (status != 'completed')
            TextButton(
              onPressed: () {},
              child: Text(loc.printOrder, style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
            ),
          if (status != 'completed')
            TextButton(
              onPressed: () {},
              child: Text(loc.trackOrder, style: TextStyle(color: theme.colorScheme.primary)),
            ),
                          ],
                        ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
                          children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loc.orderDetails,
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color),
                      ),
                      SizedBox(height: 4),
                            Text(
                        '${loc.orderIdLabel} #${_orderDetails!['orderId'] ?? _orderDetails!['_id']} • ${_formatDate(_orderDetails!['created_at']?.toString())}',
                        style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8)),
                            ),
                          ],
                        ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusDisplay(status),
                                style: TextStyle(
                      color: statusColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
              ],
            ),
            SizedBox(height: 24),

            // Main Content Grid
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Main Content (2/3 width)
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Order Status Card
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                        ),
                      ],
                    ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.orderStatus,
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color),
                            ),
                            SizedBox(height: 16),
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    _getStatusIcon(status),
                                    color: statusColor,
                                    size: 24,
                                  ),
                                ),
                                SizedBox(width: 16),
                                Expanded(
                                  child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
                                        _getStatusDisplay(status),
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: theme.textTheme.bodyLarge?.color,
                                        ),
                                      ),
                                      SizedBox(height: 4),
        Text(
                                        status == 'completed' ? loc.orderStatusCompleted
                                            : status == 'shipped' ? loc.orderStatusShipped
                                            : status == 'processing' ? loc.orderStatusProcessing
                                            : status == 'pending' ? loc.orderStatusPending
                                            : '${loc.orderStatus}: ${_getStatusDisplay(status)}',
                                        style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8)),
                                      ),
                                    ],
          ),
        ),
      ],
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),

                      // Order Items
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                            Text(
                              loc.orderItems,
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color),
                            ),
                            SizedBox(height: 16),
                            if (items.isEmpty)
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32),
                                  child: Text(loc.noItemsInOrder, style: TextStyle(color: theme.textTheme.bodyMedium?.color)),
                                ),
                              )
                            else
                              ...items.asMap().entries.map((entry) {
                                final index = entry.key;
                                final item = entry.value is Map<String, dynamic>
                                    ? entry.value
                                    : (entry.value as Map).cast<String, dynamic>();
                                return _buildOrderItemCard(item, index < items.length - 1, theme, loc);
                              }),
                          ],
          ),
        ),
      ],
                  ),
                ),
                SizedBox(width: 16),

                // Sidebar (1/3 width)
        Expanded(
                  flex: 1,
                  child: Column(
            children: [
                      // Order Summary
              Container(
                        padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                      color: theme.cardColor,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.orderSummary,
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color),
                            ),
                            SizedBox(height: 16),
                            _buildSummaryRow(loc.subtotal, '${subtotal.toStringAsFixed(2)} SAR', theme),
                            SizedBox(height: 8),
                            _buildSummaryRow(loc.shipping, shippingCost > 0 ? '${shippingCost.toStringAsFixed(2)} SAR' : loc.free, theme),
                            SizedBox(height: 8),
                            _buildSummaryRow(
                              'VAT included (${vatPct.toStringAsFixed(0)}%)',
                              '${vatAmount.toStringAsFixed(2)} SAR',
                              theme,
                            ),
                            if (platformFee > 0) ...[
                              SizedBox(height: 8),
                              _buildSummaryRow('Platform fee (included)', '${platformFee.toStringAsFixed(2)} SAR', theme),
                            ],
                            Divider(height: 32, color: theme.dividerColor),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  loc.total,
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color),
              ),
              Text(
                                  '${buyerTotal.toStringAsFixed(2)} SAR',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
                                ),
                              ],
              ),
            ],
          ),
        ),
                      SizedBox(height: 16),

                      // Shipping Information
                      if (_orderDetails!['shipping_address'] != null)
                        Container(
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                color: theme.cardColor,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
                                blurRadius: 4,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                      Text(
                                loc.shippingInformation,
                                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color),
                              ),
                              SizedBox(height: 12),
                              Text(
                                _formatShippingAddress(_orderDetails!['shipping_address'], loc),
                                style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8)),
                              ),
                            ],
                          ),
                        ),
                      SizedBox(height: 16),

                      // Payment Information
                    Container(
                        padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: theme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: (theme.brightness == Brightness.dark ? Colors.black : Colors.grey).withOpacity(0.1),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              loc.paymentInformation,
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color),
                            ),
                            SizedBox(height: 12),
                            Text(
                              _formatPaymentInfo(_orderDetails!['payment_method'], _orderDetails!['payment_status'], loc),
                              style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8)),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 16),

                      // Action Buttons
                      Column(
                        children: [
                          if ((status == 'shipped' || status == 'shipping') &&
                              items.isNotEmpty &&
                              (items[0]?['type'] != 'Pickup') &&
                              (_orderDetails!['is_trader_order'] != true) &&
                              (_orderDetails!['delivery_confirmed_at'] == null))
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                                onPressed: _handleConfirmDelivery,
                        style: ElevatedButton.styleFrom(
                                  backgroundColor: theme.colorScheme.primary,
                                  padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                                  loc.confirmDelivery,
                                  style: TextStyle(color: theme.colorScheme.onPrimary, fontSize: 16),
                          ),
                        ),
                      ),
                          if (status == 'completed') ...[
                            SizedBox(height: 8),
                            if (_existingReview != null)
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                    padding: EdgeInsets.symmetric(vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    '${loc.alreadyReviewedRating} (${_existingReview!['rating']} ⭐)',
                                    style: TextStyle(color: theme.textTheme.bodyLarge?.color, fontSize: 16),
                                  ),
                                ),
                              )
                            else
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: _handleRateOrder,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.colorScheme.primary,
                                    padding: EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: Text(
                                    loc.rateAndReview,
                                    style: TextStyle(color: theme.colorScheme.onPrimary, fontSize: 16),
                                  ),
                                ),
                              ),
                          ],
                          SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                              onPressed: () {},
                        style: ElevatedButton.styleFrom(
                                backgroundColor: theme.colorScheme.error,
                                padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                                loc.contactSupport,
                                style: TextStyle(color: theme.colorScheme.onError, fontSize: 16),
                          ),
                        ),
                      ),
                          if (status != 'completed' && status != 'canceled' && status != 'cancelled') ...[
                            SizedBox(height: 8),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {},
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: theme.colorScheme.error),
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  loc.cancelOrder,
                                  style: TextStyle(color: theme.colorScheme.error, fontSize: 16),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                    ),
                  ],
                ),
          ],
        ),
              ),
            );
          }

  @override
  Widget build(BuildContext context) {
    return Stack(
              children: [
        _buildMainScaffold(),
        if (_showRatingModal)
          _buildRatingModal(),
      ],
    );
  }

  Widget _buildOrderItemCard(Map<String, dynamic> item, bool showDivider, ThemeData theme, AppLocalizations loc) {
    final imageUrl = item['image'] ?? item['images']?[0] ?? '';
    final title = item['name'] ?? item['title'] ?? item['product_name'] ?? loc.unknownProduct;
    final price = (item['price'] is num) ? (item['price'] as num).toDouble() : double.tryParse(item['price']?.toString() ?? '') ?? 0.0;
    final quantity = (item['quantity'] is num) ? (item['quantity'] as num).toInt() : int.tryParse(item['quantity']?.toString() ?? '') ?? 1;
    final platform = item['platform'];
    final category = item['category'];
    final condition = item['condition'] ?? 'N/A';
    final type = item['type'] ?? 'N/A';
    final estimatedDelivery = item['estimated_delivery'] ?? item['estimatedDelivery'];

    return Column(
                  children: [
        Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            // Product Image
          ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: imageUrl.toString().isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imageUrl.toString().startsWith('http') ? imageUrl.toString() : '${ApiConfig.BASE_URL}/uploads/$imageUrl',
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        width: 120,
                        height: 120,
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Center(child: CircularProgressIndicator(color: theme.colorScheme.primary)),
                      ),
                      errorWidget: (context, url, error) => Container(
                        width: 120,
                        height: 120,
                        color: theme.colorScheme.surfaceContainerHighest,
                        child: Icon(Icons.image_not_supported, color: theme.iconTheme.color),
                      ),
                    )
                  : Container(
                      width: 120,
                      height: 120,
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Icon(Icons.image_not_supported, color: theme.iconTheme.color),
                    ),
            ),
            SizedBox(width: 16),

            // Product Details
            Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                          title,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: theme.textTheme.bodyLarge?.color),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                        '\$${price.toStringAsFixed(2)}${quantity > 1 ? ' x $quantity' : ''}',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: theme.textTheme.bodyLarge?.color),
                    ),
                  ],
                ),
                  SizedBox(height: 8),

                  // Seller info
                  if (_orderDetails!['seller'] != null) ...[
                Row(
                  children: [
                        Text(
                          '${loc.sellerLabel}: ${_orderDetails!['seller']?['name'] ?? 'Unknown'}',
                          style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8), fontSize: 14),
                        ),
                        if (_orderDetails!['seller']?['rating'] != null) ...[
                    SizedBox(width: 8),
                          Row(
                            children: [
                              Icon(Icons.star, size: 14, color: theme.colorScheme.primary),
                              SizedBox(width: 2),
                              Text(
                                '${_orderDetails!['seller']?['rating']}',
                                style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8), fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                    SizedBox(height: 8),
                  ],

                  // Platform and Category with Icons — use icon only when it's a String (filename) to avoid type error
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                        children: [
                      if (platform != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${loc.platformLabel}: ', style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8), fontSize: 12)),
                            if (platform['icon'] != null)
                              _platformOrCategoryIconWidget(
                                context,
                                platform['icon'],
                                '${ApiConfig.BASE_URL}/uploads/platforms/',
                                theme,
                              ),
                          SizedBox(width: 4),
                          Text(
                              platform['name'] ?? platform.toString(),
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: theme.textTheme.bodyMedium?.color),
                          ),
                        ],
                      ),
                      if (category != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${loc.categoryLabel}: ', style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8), fontSize: 12)),
                            if (category['icon'] != null)
                              _platformOrCategoryIconWidget(
                                context,
                                category['icon'],
                                '${ApiConfig.BASE_URL}/uploads/categories/',
                                theme,
                              ),
                            SizedBox(width: 4),
                    Text(
                              category['name'] ?? category.toString(),
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: theme.textTheme.bodyMedium?.color),
                            ),
                          ],
                    ),
                  ],
                ),
                  SizedBox(height: 8),

                  // Additional details
                  Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      Text('${loc.conditionLabel}: $condition', style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8), fontSize: 12)),
                      Text('${loc.quantity}: $quantity', style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8), fontSize: 12)),
                      if (type != null && type != 'N/A')
                        Text('${loc.type}: $type', style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8), fontSize: 12)),
                      if (estimatedDelivery != null)
                        Text('${loc.estDelivery}: $estimatedDelivery', style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8), fontSize: 12)),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
        if (showDivider) ...[
          SizedBox(height: 16),
          Divider(color: theme.dividerColor),
          SizedBox(height: 16),
        ],
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8))),
        Text(value, style: TextStyle(fontWeight: FontWeight.w500, color: theme.textTheme.bodyLarge?.color)),
      ],
    );
  }

  String _formatShippingAddress(dynamic shippingAddress, AppLocalizations loc) {
    if (shippingAddress == null) return loc.noShippingAddress;
    if (shippingAddress is Map) {
      final street = shippingAddress['street'] ?? shippingAddress['address'] ?? '';
      final city = shippingAddress['city'] ?? '';
      final state = shippingAddress['state'] ?? '';
      final zip = shippingAddress['zip'] ?? shippingAddress['postal_code'] ?? '';
      final country = shippingAddress['country'] ?? '';
      
      final parts = [street, city, state, zip, country].where((p) => p.toString().isNotEmpty).toList();
      return parts.isEmpty ? loc.noShippingAddress : parts.join(', ');
    }
    return shippingAddress.toString();
  }

  String _formatPaymentInfo(dynamic paymentMethod, dynamic paymentStatus, AppLocalizations loc) {
    String method = 'N/A';
    String status = paymentStatus?.toString() ?? 'N/A';
    
    if (paymentMethod != null) {
      if (paymentMethod is String) {
        method = paymentMethod;
      } else if (paymentMethod is Map) {
        method = paymentMethod['type'] ?? paymentMethod.toString();
        if (paymentMethod['last4'] != null) {
          method += '\n**** **** **** ${paymentMethod['last4']}';
        }
        if (paymentMethod['expiryDate'] != null) {
          method += '\nExpires ${paymentMethod['expiryDate']}';
        }
      }
    }
    
    return '${loc.paymentMethod}: $method\n${loc.orderStatus}: $status';
  }

  Widget _buildRatingModal() {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Stack(
      children: [
        // Backdrop
        GestureDetector(
          onTap: () {
            setState(() {
              _showRatingModal = false;
            });
          },
          child: Container(
            color: theme.shadowColor.withOpacity(0.5),
          ),
        ),
        // Modal
        Center(
          child: Container(
            margin: EdgeInsets.all(16),
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
            color: theme.cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            constraints: BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  loc.rateTheOrders,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: theme.textTheme.titleLarge?.color),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 24),
                
                // Star Rating
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (_rating == index + 1) {
                            _rating = 0;
          } else {
                            _rating = index + 1;
                          }
                        });
                      },
                      child: Icon(
                        index < _rating ? Icons.star : Icons.star_border,
                        size: 48,
                        color: index < _rating ? theme.colorScheme.primary : theme.dividerColor,
                      ),
                    );
                  }),
                ),
                SizedBox(height: 24),

                // Review Text Field
                TextField(
                  controller: _reviewController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: loc.writeReviewOptional,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _review = value;
                    });
                  },
                ),
                SizedBox(height: 24),

                // Buttons
                Row(
        children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
              setState(() {
                            _showRatingModal = false;
                            _rating = 0;
                            _review = '';
                            _reviewController.clear();
              });
            },
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(loc.cancel),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _handleSubmitRating,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          padding: EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                    child: Text(
                          loc.done,
                          style: TextStyle(color: theme.colorScheme.onPrimary),
                      ),
                    ),
                  ),
                  ],
                ),
              ],
            ),
          ),
      ),
      ],
    );
  }
}
