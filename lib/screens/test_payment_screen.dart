import 'package:flutter/material.dart';
import 'package:gaming_app/services/cart_service.dart';
import 'package:provider/provider.dart';

class TestPaymentScreen extends StatefulWidget {
  final String sessionId;
  final String paymentId;
  final double amount;
  final Function(bool success, String? message)? onPaymentComplete;

  const TestPaymentScreen({
    super.key,
    required this.sessionId,
    required this.paymentId,
    required this.amount,
    this.onPaymentComplete,
  });

  @override
  State<TestPaymentScreen> createState() => _TestPaymentScreenState();
}

class _TestPaymentScreenState extends State<TestPaymentScreen> {
  bool _isProcessing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Payment'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.payment,
                    size: 64,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Complete Your Payment',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${widget.amount.toStringAsFixed(2)} SAR',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Session ID: ${widget.sessionId}', style: const TextStyle(fontSize: 12)),
                        Text('Payment ID: ${widget.paymentId}', style: const TextStyle(fontSize: 12)),
                        const Text('Test Mode: Simulation Only', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'This is a test payment screen. In production, this would integrate with the actual Moyasar payment gateway.',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : () => _handlePayment(true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        '✅ Simulate Successful Payment',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : () => _handlePayment(false),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  '❌ Simulate Failed Payment',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: _isProcessing ? null : _cancelPayment,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Cancel Payment',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handlePayment(bool success) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      if (success) {
        // Simulate successful payment
        final cartService = Provider.of<CartService>(context, listen: false);
        final completed = await cartService.completeCheckout(
          sessionId: widget.sessionId,
          shippingAddress: const {
            'city': 'Riyadh',
            'address': 'Test Address',
          },
        );

        if (completed) {
          widget.onPaymentComplete?.call(true, 'Payment completed successfully');
          if (mounted) {
            Navigator.of(context).pop(true);
          }
        } else {
          widget.onPaymentComplete?.call(false, 'Failed to complete payment');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Payment processing failed: ${cartService.errorMessage}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        // Simulate failed payment
        widget.onPaymentComplete?.call(false, 'Payment failed');
        if (mounted) {
          Navigator.of(context).pop(false);
        }
      }
    } catch (e) {
      widget.onPaymentComplete?.call(false, 'Error processing payment: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  void _cancelPayment() {
    widget.onPaymentComplete?.call(false, 'Payment cancelled by user');
    Navigator.of(context).pop(false);
  }
}