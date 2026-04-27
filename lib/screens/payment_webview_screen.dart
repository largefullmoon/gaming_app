import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentWebViewScreen extends StatefulWidget {
  final String paymentUrl;
  final String title;
  final Function(bool success, String? message)? onPaymentComplete;

  const PaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    this.title = 'Payment',
    this.onPaymentComplete,
  });

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    try {
      // Validate URL
      final uri = Uri.parse(widget.paymentUrl);
      if (!uri.hasScheme || (!uri.scheme.startsWith('http'))) {
        throw Exception('Invalid payment URL scheme');
      }

      _controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (int progress) {
              if (mounted) {
                setState(() {
                  _isLoading = progress < 100;
                });
              }
            },
            onPageStarted: (String url) {
              if (mounted) {
                setState(() {
                  _isLoading = true;
                  _errorMessage = null;
                });
              }
            },
            onPageFinished: (String url) {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                });
              }
              
              // Check if payment is complete based on URL patterns
              _checkPaymentStatus(url);
            },
            onWebResourceError: (WebResourceError error) {
              if (mounted) {
                setState(() {
                  _isLoading = false;
                  if (error.description.contains('ERR_CLEARTEXT_NOT_PERMITTED')) {
                    _errorMessage = 'Network security error. Please check your internet connection and try again.';
                  } else {
                    _errorMessage = 'Failed to load payment page: ${error.description}';
                  }
                });
              }
            },
            onNavigationRequest: (NavigationRequest request) {
              // Handle special URLs that might indicate payment completion
              if (_isPaymentCompleteUrl(request.url)) {
                _handlePaymentCompletion(request.url);
                return NavigationDecision.prevent;
              }
              
              // Allow navigation to payment-related domains
              if (_isAllowedDomain(request.url)) {
                return NavigationDecision.navigate;
              }
              
              // For external domains, launch in external browser
              _launchExternalUrl(request.url);
              return NavigationDecision.prevent;
            },
          ),
        )
        ..loadRequest(Uri.parse(widget.paymentUrl));
    } catch (e) {
      setState(() {
        _errorMessage = 'Error initializing payment: $e';
        _isLoading = false;
      });
    }
  }

  bool _isPaymentCompleteUrl(String url) {
    // Check for custom URL schemes that indicate payment completion
    return url.startsWith('success://') || 
           url.startsWith('failed://') || 
           url.startsWith('cancelled://') ||
           url.contains('success=true') || 
           url.contains('status=paid') ||
           url.contains('status=failed') ||
           url.contains('status=cancelled');
  }

  bool _isAllowedDomain(String url) {
    try {
      final uri = Uri.parse(url);
      final allowedDomains = [
        'moyasar.com',
        'api.moyasar.com',
        'checkout.moyasar.com',
        'cdn.moyasar.com',
        'localhost',
        '127.0.0.1',
        '192.168.100.27', // Correct backend server IP
        '192.168.100.250', // Old IP for compatibility
      ];
      
      return allowedDomains.any((domain) => 
        uri.host.contains(domain) || uri.host.endsWith(domain));
    } catch (e) {
      return false;
    }
  }

  void _launchExternalUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      // Handle error silently or show user feedback
    }
  }

  void _checkPaymentStatus(String url) {
    // Parse URL for payment status indicators
    if (url.startsWith('success://') || url.contains('status=paid')) {
      widget.onPaymentComplete?.call(true, 'Payment completed successfully');
      _navigateBack(true);
    } else if (url.startsWith('failed://') || url.contains('status=failed')) {
      widget.onPaymentComplete?.call(false, 'Payment failed');
      _navigateBack(false);
    } else if (url.startsWith('cancelled://') || url.contains('status=cancelled')) {
      widget.onPaymentComplete?.call(false, 'Payment cancelled');
      _navigateBack(false);
    }
  }

  void _handlePaymentCompletion(String url) {
    // Extract payment details from URL if needed
    _checkPaymentStatus(url);
  }

  void _navigateBack(bool success) {
    if (mounted) {
      Navigator.of(context).pop(success);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            widget.onPaymentComplete?.call(false, 'Payment cancelled by user');
            Navigator.of(context).pop(false);
          },
        ),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: _errorMessage != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Payment Error',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.red[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      _errorMessage!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      widget.onPaymentComplete?.call(false, _errorMessage);
                      Navigator.of(context).pop(false);
                    },
                    child: const Text('Close'),
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                WebViewWidget(controller: _controller),
                if (_isLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  ),
              ],
            ),
    );
  }
}