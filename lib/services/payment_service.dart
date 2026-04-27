import 'package:flutter/foundation.dart';
import 'package:moyasar/moyasar.dart';
import 'package:gaming_app/models/ad_model.dart';

class PaymentService extends ChangeNotifier {
  // Moyasar Configuration
  static const String _publishableKey = 'pk_test_PtXX7r1XnRAQnV5uFNQMqReydsEQ2Xj4VahYnAyB';
  
  bool _isProcessingPayment = false;
  String? _lastPaymentId;
  String? _lastPaymentStatus;

  bool get isProcessingPayment => _isProcessingPayment;
  String? get lastPaymentId => _lastPaymentId;
  String? get lastPaymentStatus => _lastPaymentStatus;

  /// Create payment configuration for an ad purchase
  PaymentConfig createPaymentConfig({
    required Ad ad,
    required String buyerEmail,
    required String buyerName,
    String? description,
  }) {
    // Convert price to halala (smallest currency unit in SAR)
    // 1 SAR = 100 halala
    final int amountInHalala = (ad.price * 100).round();
    
    return PaymentConfig(
      publishableApiKey: _publishableKey,
      amount: amountInHalala, // Amount in halala
      description: description ?? 'Purchase: ${ad.title}',
      metadata: {
        'ad_id': ad.id,
        'ad_title': ad.title,
        'seller_id': ad.sellerId ?? 'unknown',
        'buyer_email': buyerEmail,
        'buyer_name': buyerName,
        'purchase_type': 'gaming_item',
      },
      applePay: ApplePayConfig(
        merchantId: 'merchant.com.gaming-app',
        label: 'Gaming Marketplace',
        manual: false,
        saveCard: false,
      ),
    );
  }

  /// Process payment callback for handling payment results
  void onPaymentResult(dynamic result, {
    required Ad ad,
    required String buyerEmail,
    required String buyerName,
    VoidCallback? onSuccess,
    VoidCallback? onFailure,
  }) async {
    try {
      _isProcessingPayment = true;
      notifyListeners();

      if (result is PaymentResponse) {
        _lastPaymentId = result.id;
        _lastPaymentStatus = result.status.toString();

        switch (result.status) {
          case PaymentStatus.paid:
            // Payment successful - create order in backend
            await _createOrder(ad, result);
            
            // Notify seller about the sale
            await _notifySeller(ad, buyerName, result);
            
            onSuccess?.call();
            break;
            
          case PaymentStatus.failed:
            onFailure?.call();
            break;
            
          case PaymentStatus.initiated:
            // Handle 3DS redirection if needed
            break;
            
          case PaymentStatus.authorized:
            // Handle authorized payment (may need capture)
            break;
            
          case PaymentStatus.captured:
            // Handle captured payment
            break;
        }
      }

    } catch (e) {
      _lastPaymentStatus = 'failed';
      onFailure?.call();
      if (kDebugMode) {
        print('Payment processing error: $e');
      }
    } finally {
      _isProcessingPayment = false;
      notifyListeners();
    }
  }

  /// Create order record in backend after successful payment
  Future<void> _createOrder(Ad ad, PaymentResponse paymentResult) async {
    try {
      // TODO: Implement API call to create order
      // This should call your backend API to:
      // 1. Create order record
      // 2. Update ad status to 'sold'
      // 3. Create transaction record
      // 4. Update user purchase history
      
      print('Creating order for ad: ${ad.id}, payment: ${paymentResult.id}');
      
      // Example API call structure:
      /*
      final response = await http.post(
        Uri.parse('$baseUrl/api/orders'),
        headers: {
          'Authorization': 'Bearer ${AuthService.instance.token}',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'ad_id': ad.id,
          'payment_id': paymentResult.id,
          'amount': ad.price,
          'currency': 'SAR',
          'payment_method': paymentResult.source['type'],
          'status': 'completed',
          'metadata': paymentResult.metadata,
        }),
      );
      */
      
    } catch (e) {
      print('Error creating order: $e');
      // Don't rethrow here as payment was already successful
    }
  }

  /// Notify seller about successful sale
  Future<void> _notifySeller(Ad ad, String buyerName, PaymentResponse paymentResult) async {
    try {
      // TODO: Implement notification to seller
      // This should send notification to the seller about the sale
      
      print('Notifying seller about sale: ${ad.title} to $buyerName');
      
      // Example notification call:
      /*
      await http.post(
        Uri.parse('$baseUrl/api/notifications'),
        headers: {
          'Authorization': 'Bearer ${AuthService.instance.token}',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'recipient_id': ad.sellerId,
          'type': 'sale_notification',
          'title': 'Item Sold!',
          'message': 'Your item "${ad.title}" has been sold to $buyerName',
          'data': {
            'ad_id': ad.id,
            'payment_id': paymentResult.id,
            'buyer_name': buyerName,
          },
        }),
      );
      */
      
    } catch (e) {
      print('Error notifying seller: $e');
      // Don't rethrow as this is not critical
    }
  }

  /// Get payment status by ID
  Future<PaymentStatus?> getPaymentStatus(String paymentId) async {
    try {
      // TODO: Implement API call to check payment status
      // This would call Moyasar API or your backend to check payment status
      return null;
    } catch (e) {
      print('Error getting payment status: $e');
      return null;
    }
  }

  /// Refund a payment (for admin/seller use)
  Future<bool> refundPayment(String paymentId, double amount) async {
    try {
      // TODO: Implement refund functionality
      // This would call Moyasar API to process refund
      return false;
    } catch (e) {
      print('Error processing refund: $e');
      return false;
    }
  }

  /// Clear payment state
  void clearPaymentState() {
    _lastPaymentId = null;
    _lastPaymentStatus = null;
    notifyListeners();
  }
}