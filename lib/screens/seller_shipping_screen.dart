import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../NavBar.dart';
import '../l10n/app_localizations.dart';
import '../services/seller_shipping_service.dart';

class SellerShippingScreen extends StatefulWidget {
  const SellerShippingScreen({super.key});

  @override
  State<SellerShippingScreen> createState() => _SellerShippingScreenState();
}

class _SellerShippingScreenState extends State<SellerShippingScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final svc = Provider.of<SellerShippingService>(context, listen: false);
      await Future.wait([
        svc.loadCities(),
        svc.loadPendingShipments(),
        svc.loadShippedOrders(),
      ]);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _openUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // ignore
    }
  }

  Future<void> _showBlockingLoader(String message) async {
    final theme = Theme.of(context);
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: theme.dialogBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                minHeight: 4,
                backgroundColor: theme.dividerColor.withOpacity(0.3),
                valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _closeBlockingLoader() {
    if (!mounted) return;
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  String _string(dynamic v) => (v ?? '').toString();

  String _formatDate(dynamic v) {
    if (v == null) return '';
    try {
      final dt = v is DateTime ? v : DateTime.tryParse(v.toString());
      if (dt == null) return v.toString();
      final local = dt.toLocal();
      String two(int n) => n.toString().padLeft(2, '0');
      return '${local.year}-${two(local.month)}-${two(local.day)} ${two(local.hour)}:${two(local.minute)}';
    } catch (_) {
      return v.toString();
    }
  }

  Widget _infoRow(String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showTrackingDetailsDialog({
    required String orderDbId,
    required String fallbackTracking,
  }) async {
    final svc = Provider.of<SellerShippingService>(context, listen: false);

    await _showBlockingLoader('Fetching tracking…');
    try {
      final res = await svc.trackShipping(orderDbId);
      _closeBlockingLoader();
      if (!mounted) return;

      // Backend shape: { success, msg, data: { shipments: [...] } }
      final data = res['data'];
      final shipments = (data is Map ? data['shipments'] : null) as List?;
      final shipment = (shipments != null && shipments.isNotEmpty)
          ? (shipments.first is Map ? shipments.first as Map : null)
          : null;

      final trackingNumber = _string(shipment?['tracking_number']).trim().isNotEmpty
          ? _string(shipment?['tracking_number']).trim()
          : fallbackTracking;
      final statusLabel = _string(shipment?['status_label']).trim();
      final statusCode = _string(shipment?['status']).trim();

      final trackingInfo = (shipment?['tracking_info'] as List?) ?? const [];

      showDialog<void>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('Tracking'),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520, maxHeight: 520),
              child: Scrollbar(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _infoRow('Tracking', trackingNumber),
                          _infoRow('Status', statusLabel.isNotEmpty ? statusLabel : statusCode),
                          _infoRow('Created', _formatDate(shipment?['created_at'])),
                          _infoRow('Pickup', _formatDate(shipment?['pickup_date'])),
                          _infoRow('Delivered', _formatDate(shipment?['delivery_date'])),
                          _infoRow('Received', _formatDate(shipment?['received_at'])),
                          _infoRow('Weight', _string(shipment?['actual_weight'])),
                          _infoRow(
                            'Value',
                            '${_string(shipment?['declared_value'])} ${_string(shipment?['currency'])}'.trim(),
                          ),
                          _infoRow(
                            'COD',
                            '${_string(shipment?['cod_amount'])} ${_string(shipment?['currency'])}'.trim(),
                          ),
                          _infoRow('From city', _string(shipment?['collection_city'])),
                          _infoRow('From address', _string(shipment?['collection_address'])),
                          _infoRow('To city', _string(shipment?['delivery_city'])),
                          _infoRow('To address', _string(shipment?['delivery_address'])),
                          _infoRow('Customer', _string(shipment?['customer_name'])),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Updates',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    if (trackingInfo.isEmpty)
                      Text(
                        'No tracking updates available yet.',
                        style: TextStyle(color: Colors.grey[600]),
                      )
                    else
                      ...trackingInfo.map((e) {
                        final m = e is Map ? e : <String, dynamic>{};
                        final tLabel = _string(m['status_label']).trim();
                        final tStatus = _string(m['status']).trim();
                        final desc = _string(m['description'] ?? m['message'] ?? m['note']).trim();
                        final at = _formatDate(m['created_at'] ?? m['timestamp'] ?? m['date']);
                        final city = _string(m['city']).trim();

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      tLabel.isNotEmpty ? tLabel : (tStatus.isNotEmpty ? tStatus : 'Update'),
                                      style: const TextStyle(fontWeight: FontWeight.w700),
                                    ),
                                  ),
                                  if (at.isNotEmpty)
                                    Text(
                                      at,
                                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                    ),
                                ],
                              ),
                              if (desc.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(desc),
                              ],
                              if (city.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                Text(
                                  city,
                                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      _closeBlockingLoader();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Track failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: theme.scaffoldBackgroundColor,
      drawer: NavBar(currentRoute: 'seller_shipping'),
      appBar: AppBar(
        backgroundColor: theme.scaffoldBackgroundColor,
        foregroundColor: theme.iconTheme.color,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.menu, color: theme.iconTheme.color),
          onPressed: () => _scaffoldKey.currentState?.openDrawer(),
        ),
        title: Text(
          loc.shippingSeller,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.iconTheme.color,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: theme.colorScheme.primary,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: theme.iconTheme.color?.withOpacity(0.7),
          labelStyle: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          unselectedLabelStyle: theme.textTheme.labelLarge,
          tabs: [
            Tab(text: loc.pending),
            Tab(text: loc.shipped),
          ],
        ),
      ),
      body: Consumer<SellerShippingService>(
        builder: (context, svc, child) {
          if (svc.isLoading && svc.pendingOrders.isEmpty && svc.shippedOrders.isEmpty) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
              ),
            );
          }

          if (svc.errorMessage != null &&
              svc.pendingOrders.isEmpty &&
              svc.shippedOrders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 48, color: theme.colorScheme.error),
                    const SizedBox(height: 12),
                    Text(
                      svc.errorMessage!,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () async {
                        await svc.loadPendingShipments();
                        await svc.loadShippedOrders();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                      ),
                      child: Text(loc.tryAgain),
                    ),
                  ],
                ),
              ),
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildPendingTab(svc),
              _buildShippedTab(svc),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPendingTab(SellerShippingService svc) {
    if (svc.pendingOrders.isEmpty) {
      return const Center(child: Text('No pending shipments.'));
    }

    return RefreshIndicator(
      onRefresh: () => svc.loadPendingShipments(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: svc.pendingOrders.length,
        itemBuilder: (context, index) {
          final order = svc.pendingOrders[index];
          final id = (order['_id'] ?? order['id'] ?? '').toString();
          final orderId = (order['orderId'] ?? order['order_id'] ?? '').toString();
          final buyer = order['buyer'] is Map ? order['buyer'] as Map : null;
          final buyerName = buyer?['name']?.toString() ?? 'Buyer';
          final city = (order['delivery_city'] ?? order['shipping_address']?['city'] ?? '').toString();
          final address =
              (order['delivery_address'] ?? order['shipping_address']?['address'] ?? '').toString();

          return Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orderId.isNotEmpty ? 'Order: $orderId' : 'Order',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text('Buyer: $buyerName'),
                  if (city.isNotEmpty) Text('City: $city'),
                  if (address.isNotEmpty) Text('Address: $address'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _showCreateShippingDialog(orderDbId: id, order: order),
                          child: const Text('Create shipping'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildShippedTab(SellerShippingService svc) {
    if (svc.shippedOrders.isEmpty) {
      return const Center(child: Text('No shipped orders.'));
    }

    return RefreshIndicator(
      onRefresh: () => svc.loadShippedOrders(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: svc.shippedOrders.length,
        itemBuilder: (context, index) {
          final order = svc.shippedOrders[index];
          final id = (order['_id'] ?? order['id'] ?? '').toString();
          final orderId = (order['orderId'] ?? '').toString();
          final tracking = (order['shipping_tracking_number'] ?? '').toString();
          final labelUrl = (order['shipping_label_url'] ?? '').toString();
          final status = (order['shipping_status_label'] ?? order['shipping_status'] ?? '').toString();

          return Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    orderId.isNotEmpty ? 'Order: $orderId' : 'Order',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  if (tracking.isNotEmpty) Text('Tracking: $tracking'),
                  if (status.isNotEmpty) Text('Status: $status'),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            await _showTrackingDetailsDialog(
                              orderDbId: id,
                              fallbackTracking: tracking,
                            );
                          },
                          child: const Text('Track'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: labelUrl.isEmpty ? null : () => _openUrl(labelUrl),
                          child: const Text('Label'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () async {
                            try {
                              final svc = Provider.of<SellerShippingService>(context, listen: false);
                              await svc.cancelShipping(id);
                              await svc.loadShippedOrders();
                              await svc.loadPendingShipments();
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Shipping cancelled')),
                              );
                            } catch (e) {
                              if (!mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Cancel failed: $e')),
                              );
                            }
                          },
                          child: const Text('Cancel'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _showCreateShippingDialog({
    required String orderDbId,
    required Map<String, dynamic> order,
  }) async {
    final collectionCityCtrl = TextEditingController();
    final collectionAddressCtrl = TextEditingController();
    final collectionPhoneCtrl = TextEditingController();
    final deliveryPhoneCtrl = TextEditingController();
    final weightCtrl = TextEditingController(text: '1');
    final piecesCtrl = TextEditingController(text: '1');

    final deliveryCity = (order['delivery_city'] ?? order['shipping_address']?['city'] ?? '').toString();
    final deliveryAddress =
        (order['delivery_address'] ?? order['shipping_address']?['address'] ?? '').toString();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocalState) {
          final svc = Provider.of<SellerShippingService>(context, listen: false);
          if (collectionCityCtrl.text.trim().isEmpty && svc.cities.isNotEmpty) {
            collectionCityCtrl.text = svc.cities.first;
          }

          return AlertDialog(
        title: const Text('Create shipping'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Delivery city: ${deliveryCity.isEmpty ? '-' : deliveryCity}'),
              Text('Delivery address: ${deliveryAddress.isEmpty ? '-' : deliveryAddress}'),
              const SizedBox(height: 12),
              if (svc.cities.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: svc.cities.contains(collectionCityCtrl.text.trim())
                      ? collectionCityCtrl.text.trim()
                      : svc.cities.first,
                  items: svc.cities
                      .map(
                        (c) => DropdownMenuItem<String>(
                          value: c,
                          child: Text(c),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setLocalState(() {
                      collectionCityCtrl.text = value;
                    });
                  },
                  decoration: const InputDecoration(
                    labelText: 'Collection city (seller)',
                  ),
                )
              else
                TextField(
                  controller: collectionCityCtrl,
                  decoration: const InputDecoration(labelText: 'Collection city (seller)'),
                ),
              TextField(
                controller: collectionAddressCtrl,
                decoration: const InputDecoration(labelText: 'Collection address (seller)'),
              ),
              TextField(
                controller: collectionPhoneCtrl,
                decoration: const InputDecoration(labelText: 'Collection phone (seller)'),
                keyboardType: TextInputType.phone,
              ),
              TextField(
                controller: deliveryPhoneCtrl,
                decoration: const InputDecoration(labelText: 'Delivery phone (buyer)'),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: weightCtrl,
                      decoration: const InputDecoration(labelText: 'Weight (kg)'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: piecesCtrl,
                      decoration: const InputDecoration(labelText: 'Pieces'),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                // If user didn't type and we have cities list, default to first
                final collectionCity = collectionCityCtrl.text.trim().isNotEmpty
                    ? collectionCityCtrl.text.trim()
                    : (svc.cities.isNotEmpty ? svc.cities.first : '');
                final res = await svc.createShipping(
                  orderId: orderDbId,
                  shippingData: {
                    'collection_city': collectionCity,
                    'collection_address': collectionAddressCtrl.text.trim(),
                    'collection_phone': collectionPhoneCtrl.text.trim(),
                    'delivery_city': deliveryCity,
                    'delivery_address': deliveryAddress,
                    'delivery_phone': deliveryPhoneCtrl.text.trim(),
                    'weight': double.tryParse(weightCtrl.text.trim()) ?? 1.0,
                    'pieces': int.tryParse(piecesCtrl.text.trim()) ?? 1,
                  },
                );

                if (!mounted) return;
                Navigator.pop(context);

                final labelUrl = res['label_url']?.toString() ?? '';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Shipping created. Tracking: ${res['tracking_number'] ?? ''}'),
                  ),
                );
                if (labelUrl.isNotEmpty) {
                  await _openUrl(labelUrl);
                }

                await svc.loadPendingShipments();
                await svc.loadShippedOrders();
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Create shipping failed: $e')),
                );
              }
            },
            child: const Text('Create'),
          ),
        ],
      );
        },
      ),
    );
  }
}

