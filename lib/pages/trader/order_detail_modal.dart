import 'package:flutter/material.dart';
import '../../models/app_models.dart';
import '../../l10n/app_localizations.dart';
import '../../utils/image_utils.dart';

class OrderDetailModal extends StatelessWidget {
  final Order order;
  final Function(String orderId, String status)? onUpdateStatus;

  const OrderDetailModal({
    Key? key,
    required this.order,
    this.onUpdateStatus,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: theme.dialogBackgroundColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: theme.dividerColor)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${order.orderNumber}',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Order Items
                  Text(
                    loc.orderItems,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 12),
                  ...order.items.map((item) => _buildOrderItem(context, item)),
                  SizedBox(height: 24),

                  // Order Summary
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Column(
                      children: [
                        _buildSummaryRow(context, loc.subtotal, '${order.totalAmount.toStringAsFixed(2)} SAR'),
                        SizedBox(height: 8),
                        _buildSummaryRow(context, loc.total, '${order.totalAmount.toStringAsFixed(2)} SAR', isTotal: true),
                        if (order.traderProfit != null) ...[
                          SizedBox(height: 8),
                          _buildSummaryRow(context, loc.yourProfit, '${order.traderProfit!.toStringAsFixed(2)} SAR', isProfit: true),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: 24),

                  // Customer Info
                  Text(
                    loc.customerInformation,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(height: 12),
                  _buildInfoCard(context, loc.nameLabel, order.buyerName ?? 'N/A'),
                  _buildInfoCard(context, loc.orderDate, _formatDate(order.createdAt)),
                  _buildInfoCard(context, loc.statusLabel, order.status.toUpperCase()),
                  SizedBox(height: 24),

                  // Actions
                  if (onUpdateStatus != null) ...[
                    if (order.status == 'pending')
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            onUpdateStatus!(order.id, 'processing');
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            padding: EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(loc.markAsProcessing),
                        ),
                      ),
                    if (order.status == 'processing')
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            onUpdateStatus!(order.id, 'completed');
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            foregroundColor: theme.colorScheme.onPrimary,
                            padding: EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(loc.markAsCompleted),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(BuildContext context, OrderItem item) {
    final theme = Theme.of(context);
    final safeImage = item.image.trim().isNotEmpty ? item.image : 'assets/images/gm1.png';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: theme.dividerColor,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ImageUtils.buildImageWidget(
                safeImage,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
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
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.textTheme.bodyLarge?.color,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Qty: ${item.quantity}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.iconTheme.color?.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${item.price.toStringAsFixed(2)} SAR',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(BuildContext context, String label, String value, {bool isTotal = false, bool isProfit = false}) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isProfit ? theme.colorScheme.primary : textColor,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: isProfit ? theme.colorScheme.primary : (isTotal ? theme.colorScheme.primary : textColor),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.iconTheme.color?.withOpacity(0.7),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
