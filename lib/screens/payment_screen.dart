import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import 'package:moyasar/moyasar.dart';
import 'package:gaming_app/models/ad_model.dart';
import 'package:gaming_app/services/payment_service.dart';
import 'package:gaming_app/services/auth_service.dart';

class PaymentScreen extends StatefulWidget {
  final Ad ad;
  
  const PaymentScreen({
    super.key,
    required this.ad,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  
  PaymentConfig? _paymentConfig;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializePayment();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  void _initializePayment() async {
    try {
      final paymentService = Provider.of<PaymentService>(context, listen: false);
      final authService = Provider.of<AuthService>(context, listen: false);
      
      // PaymentService ready for use
      
      // Pre-fill user information if available
      final user = authService.currentUser;
      if (user != null) {
        _nameController.text = user.name ?? '';
        _emailController.text = user.email ?? '';
        _mobileController.text = user.phone ?? '';
      }
      
      // Create payment configuration
      _paymentConfig = paymentService.createPaymentConfig(
        ad: widget.ad,
        buyerEmail: _emailController.text.isNotEmpty ? _emailController.text : 'buyer@example.com',
        buyerName: _nameController.text.isNotEmpty ? _nameController.text : 'Gaming User',
        description: 'Purchase: ${widget.ad.title}',
      );
      
      setState(() {
        _isLoading = false;
      });
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error initializing payment: $e')),
        );
      }
    }
  }

  void _updatePaymentConfig() {
    if (_paymentConfig != null && _formKey.currentState?.validate() == true) {
      final paymentService = Provider.of<PaymentService>(context, listen: false);
      
      setState(() {
        _paymentConfig = paymentService.createPaymentConfig(
          ad: widget.ad,
          buyerEmail: _emailController.text,
          buyerName: _nameController.text,
          description: 'Purchase: ${widget.ad.title}',
        );
      });
    }
  }

  void _onPaymentResult(dynamic result) async {
    final paymentService = Provider.of<PaymentService>(context, listen: false);
    
    paymentService.onPaymentResult(
      result,
      ad: widget.ad,
      buyerEmail: _emailController.text,
      buyerName: _nameController.text,
      onSuccess: () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment successful! Your purchase is confirmed.'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.of(context).pop(true);
        }
      },
      onFailure: () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Payment failed. Please try again.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text('Complete Purchase'),
        backgroundColor: const Color(0xFFE57373),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Item Details Card
                _buildItemDetailsCard(),
                const SizedBox(height: 20),
                
                // Buyer Information Form
                _buildBuyerInfoForm(),
                const SizedBox(height: 20),
                
                // Payment Summary
                _buildPaymentSummary(),
                const SizedBox(height: 30),
                
                // Moyasar Payment Widget
                if (_paymentConfig != null)
                  _buildPaymentWidget(),
              ],
            ),
          ),
    );
  }

  Widget _buildItemDetailsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Item Details',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              // Item Image
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: widget.ad.images.isNotEmpty
                    ? Image.network(
                        widget.ad.images.first,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(Icons.image_not_supported),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: const Icon(Icons.gamepad),
                      ),
                ),
              ),
              const SizedBox(width: 15),
              
              // Item Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.ad.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    if (widget.ad.sellerName != null)
                      Text(
                        'Seller: ${widget.ad.sellerName}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(
                      '${widget.ad.price.toStringAsFixed(2)} ${widget.ad.currency}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFE57373),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBuyerInfoForm() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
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
            const Text(
              'Buyer Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 15),
            
            // Name Field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Please enter your name';
                }
                return null;
              },
              onChanged: (value) => _updatePaymentConfig(),
            ),
            const SizedBox(height: 15),
            
            // Email Field
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email Address',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value?.isEmpty ?? true) {
                  return 'Please enter your email';
                }
                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
              onChanged: (value) => _updatePaymentConfig(),
            ),
            const SizedBox(height: 15),
            
            // Mobile Field
            TextFormField(
              controller: _mobileController,
              decoration: const InputDecoration(
                labelText: 'Mobile Number (Optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.phone),
                hintText: '+966XXXXXXXXX',
              ),
              keyboardType: TextInputType.phone,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Item Price:',
                style: TextStyle(fontSize: 16),
              ),
              Text(
                '${widget.ad.price.toStringAsFixed(2)} ${widget.ad.currency}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Processing Fee:',
                style: TextStyle(fontSize: 16),
              ),
              Text(
                'Free',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Divider(height: 30),
          
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${widget.ad.price.toStringAsFixed(2)} ${widget.ad.currency}',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE57373),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentWidget() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Payment Method',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 15),
          
          // Moyasar Payment Methods
          Column(
            children: [
              CreditCard(
                config: _paymentConfig!,
                onPaymentResult: _onPaymentResult,
              ),
              // Only show Apple Pay on iOS devices (using defaultTargetPlatform)
              if (defaultTargetPlatform == TargetPlatform.iOS) ...[
                const SizedBox(height: 10),
                const Text('or'),
                const SizedBox(height: 10),
                ApplePay(
                  config: _paymentConfig!,
                  onPaymentResult: _onPaymentResult,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}