import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:gaming_app/config/api_config.dart';
import 'package:gaming_app/services/cart_service.dart';
import 'package:gaming_app/services/auth_service.dart';
import 'package:gaming_app/l10n/app_localizations.dart';
import 'package:moyasar/moyasar.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _cityController = TextEditingController();
  final _addressController = TextEditingController();
  
  bool _isProcessing = false;
  String _paymentMethod = 'card'; // 'card' | 'wallet'

  Map<String, dynamic>? _checkoutSession;
  PaymentConfig? _paymentConfig;

  double _shippingCost = 0;
  double _vatPct = 15;
  double _feePct = 10;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _loadPlatformSettings();
  }

  Future<void> _loadPlatformSettings() async {
    try {
      final uri = Uri.parse('${ApiConfig.API_BASE_URL}/user/platform-settings');
      final res = await http.get(uri);
      if (res.statusCode != 200) return;
      final m = json.decode(res.body);
      if (m is! Map<String, dynamic>) return;
      if (!mounted) return;
      setState(() {
        _shippingCost = (m['shipping_cost'] is num)
            ? (m['shipping_cost'] as num).toDouble()
            : double.tryParse(m['shipping_cost']?.toString() ?? '') ?? 0;
        _vatPct = (m['vat_percentage'] is num)
            ? (m['vat_percentage'] as num).toDouble()
            : double.tryParse(m['vat_percentage']?.toString() ?? '') ?? 15;
        _feePct = (m['platform_fee_percentage'] is num)
            ? (m['platform_fee_percentage'] as num).toDouble()
            : double.tryParse(m['platform_fee_percentage']?.toString() ?? '') ?? 10;
      });
    } catch (_) {
      /* keep defaults */
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _loadUserInfo() {
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;
    
    if (user != null) {
      _nameController.text = user.name;
      _emailController.text = user.email;
      _mobileController.text = user.phone ?? '';
    }
  }

  void _processCheckout() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    final cartService = Provider.of<CartService>(context, listen: false);
    
    try {
      final session = await cartService.createCheckoutSession(
        paymentMethod: _paymentMethod,
      );

      final sessionId = session['session_id']?.toString();
      if (sessionId == null || sessionId.isEmpty) {
        throw Exception('Invalid checkout session id');
      }

      setState(() {
        _checkoutSession = session;
      });

      // Wallet payments complete immediately on backend; just finalize orders.
      if (_paymentMethod == 'wallet') {
        final ok = await cartService.completeCheckout(
          sessionId: sessionId,
          shippingAddress: _buildShippingAddress(),
        );

        if (mounted) {
          if (ok) {
            final loc = AppLocalizations.of(context)!;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(loc.orderPlacedSuccessMsg),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pushReplacementNamed('/order');
          } else {
            final loc = AppLocalizations.of(context)!;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(cartService.errorMessage ?? loc.failedToCompleteCheckout),
                backgroundColor: Colors.red,
              ),
            );
          }
        }

        setState(() => _isProcessing = false);
        return;
      }

      // Card payments: show Moyasar widget with backend-provided session details.
      final publishableKey =
          (session['publishable_key']?.toString().trim().isNotEmpty ?? false)
              ? session['publishable_key'].toString().trim()
              : 'pk_test_PtXX7r1XnRAQnV5uFNQMqReydsEQ2Xj4VahYnAyB';

      final amountHalala = (session['amount_halala'] is num)
          ? (session['amount_halala'] as num).toInt()
          : int.tryParse(session['amount_halala']?.toString() ?? '') ?? 0;

      if (amountHalala <= 0) {
        throw Exception('Invalid payment amount returned from backend');
      }

      setState(() {
        final loc = AppLocalizations.of(context)!;
        _paymentConfig = PaymentConfig(
          publishableApiKey: publishableKey,
          amount: amountHalala,
          description: session['description']?.toString() ?? loc.checkoutPayment,
          metadata: {
            'session_id': sessionId,
            'source': 'mobile_app',
          },
        );
      });
      
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${AppLocalizations.of(context)!.errorProcessingCheckout}: $e')),
        );
      }
    }
  }

  Map<String, dynamic> _buildShippingAddress() {
    return {
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _mobileController.text.trim(),
      'city': _cityController.text.trim(),
      'address': _addressController.text.trim(),
    };
  }

  Future<void> _onPaymentResult(dynamic result) async {
    final cartService = Provider.of<CartService>(context, listen: false);
    final sessionId = _checkoutSession?['session_id']?.toString();

    if (sessionId == null || sessionId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.missingCheckoutSession)),
      );
      return;
    }

    if (result is! PaymentResponse) {
      return;
    }

    if (result.status == PaymentStatus.paid) {
      setState(() => _isProcessing = true);
      try {
        await cartService.processCheckoutCallback(
          sessionId: sessionId,
          paymentId: result.id,
          status: 'paid',
        );

        final ok = await cartService.completeCheckout(
          sessionId: sessionId,
          shippingAddress: _buildShippingAddress(),
        );

        if (!mounted) return;
        final loc = AppLocalizations.of(context)!;
        if (ok) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(loc.paymentSuccessfulOrderPlaced),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pushReplacementNamed('/order');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(cartService.errorMessage ?? loc.failedToFinalizeOrder),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${AppLocalizations.of(context)!.paymentVerificationFailed}: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        if (mounted) setState(() => _isProcessing = false);
      }
    } else if (result.status == PaymentStatus.failed) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.paymentFailedTryAgain),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(loc.checkout),
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        foregroundColor: theme.appBarTheme.foregroundColor ?? theme.iconTheme.color,
        elevation: 0,
      ),
      body: Consumer<CartService>(
        builder: (context, cartService, child) {
          if (cartService.isLoading) {
            return Center(child: CircularProgressIndicator(color: theme.primaryColor));
          }

          if (cartService.cartOrders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: theme.iconTheme.color?.withOpacity(0.5),
                  ),
                  SizedBox(height: 20),
                  Text(
                    loc.emptyCart,
                    style: TextStyle(
                      fontSize: 18,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOrderSummary(cartService, theme, loc, isDark),
                const SizedBox(height: 20),
                _buildBuyerInfoForm(theme, loc, isDark),
                const SizedBox(height: 30),
                _buildPaymentMethodSelector(theme, loc, isDark),
                const SizedBox(height: 20),
                _buildCheckoutButton(theme, loc),

                if (_paymentMethod == 'card' && _paymentConfig != null) ...[
                  const SizedBox(height: 20),
                  _buildMoyasarWidget(theme, loc, isDark),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOrderSummary(CartService cartService, ThemeData theme, AppLocalizations loc, bool isDark) {
    final grossSubtotal = cartService.totalAmount;
    final vatPortion = (grossSubtotal * _vatPct / 100);
    final feePortion = (grossSubtotal * _feePct / 100);
    final grandTotal = grossSubtotal + _shippingCost;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.black).withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.orderSummary,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 15),
          ...cartService.cartOrders.expand((order) =>
            order.items.map((item) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                    child: Icon(Icons.gamepad, color: theme.iconTheme.color),
                  ),
                  const SizedBox(width: 15),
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${loc.qtyLabel}: ${item.quantity}',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${item.lineGrossTotal.toStringAsFixed(2)} SAR',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            )),
          ),
          Divider(height: 30, color: theme.dividerColor),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${loc.subtotal}:',
                style: TextStyle(fontSize: 14, color: theme.textTheme.bodyLarge?.color),
              ),
              Text(
                '${grossSubtotal.toStringAsFixed(2)} SAR',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'VAT included (${_vatPct.toStringAsFixed(0)}%)',
                style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.85)),
              ),
              Text(
                '${vatPortion.toStringAsFixed(2)} SAR',
                style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.85)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Platform fee included (${_feePct.toStringAsFixed(0)}%)',
                style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.85)),
              ),
              Text(
                '${feePortion.toStringAsFixed(2)} SAR',
                style: TextStyle(fontSize: 12, color: theme.textTheme.bodyMedium?.color?.withOpacity(0.85)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${loc.shipping}:',
                style: TextStyle(fontSize: 14, color: theme.textTheme.bodyLarge?.color),
              ),
              Text(
                _shippingCost > 0 ? '${_shippingCost.toStringAsFixed(2)} SAR' : '—',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.textTheme.bodyLarge?.color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${loc.totalAmount}:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.textTheme.titleLarge?.color,
                ),
              ),
              Text(
                '${grandTotal.toStringAsFixed(2)} SAR',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBuyerInfoForm(ThemeData theme, AppLocalizations loc, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.black).withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              loc.buyerInformation,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.textTheme.titleLarge?.color,
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: loc.fullName,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(Icons.person, color: theme.iconTheme.color),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return loc.pleaseEnterName;
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: loc.emailAddress,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(Icons.email, color: theme.iconTheme.color),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return loc.pleaseEnterEmail;
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
                  return loc.pleaseEnterValidEmail;
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _mobileController,
              decoration: InputDecoration(
                labelText: loc.mobileNumberOptional,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone, color: theme.iconTheme.color),
                hintText: '+966XXXXXXXXX',
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _cityController,
              decoration: InputDecoration(
                labelText: loc.city,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city, color: theme.iconTheme.color),
              ),
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return loc.pleaseEnterCity;
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: loc.address,
                border: const OutlineInputBorder(),
                prefixIcon: Icon(Icons.home_outlined, color: theme.iconTheme.color),
              ),
              validator: (value) {
                if (value?.trim().isEmpty ?? true) {
                  return loc.pleaseEnterAddress;
                }
                return null;
              },
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodSelector(ThemeData theme, AppLocalizations loc, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.black).withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.paymentMethod,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 10),
          RadioListTile<String>(
            value: 'card',
            groupValue: _paymentMethod,
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                _paymentMethod = v;
                _paymentConfig = null;
                _checkoutSession = null;
              });
            },
            title: Text(loc.creditDebitCardMoyasar, style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
          ),
          RadioListTile<String>(
            value: 'wallet',
            groupValue: _paymentMethod,
            onChanged: (v) {
              if (v == null) return;
              setState(() {
                _paymentMethod = v;
                _paymentConfig = null;
                _checkoutSession = null;
              });
            },
            title: Text(loc.wallet, style: TextStyle(color: theme.textTheme.bodyLarge?.color)),
          ),
        ],
      ),
    );
  }

  Widget _buildMoyasarWidget(ThemeData theme, AppLocalizations loc, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : Colors.black).withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            loc.cardPayment,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: theme.textTheme.titleLarge?.color,
            ),
          ),
          const SizedBox(height: 12),
          CreditCard(
            config: _paymentConfig!,
            onPaymentResult: _onPaymentResult,
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton(ThemeData theme, AppLocalizations loc) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isProcessing ? null : _processCheckout,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: _isProcessing
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.onPrimary),
              ),
            )
          : Text(
              loc.continueLabel,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onPrimary,
              ),
            ),
      ),
    );
  }
}