import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/notification_service.dart';
import '../../models/app_models.dart';
import '../../l10n/app_localizations.dart';

class TraderNotifications extends StatefulWidget {
  const TraderNotifications({Key? key}) : super(key: key);

  @override
  State<TraderNotifications> createState() => _TraderNotificationsState();
}

class _TraderNotificationsState extends State<TraderNotifications> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notificationService = Provider.of<NotificationService>(context, listen: false);
      notificationService.loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(loc.notifications),
        actions: [
          Consumer<NotificationService>(
            builder: (context, notificationService, child) {
              final unreadCount = notificationService.notifications
                  .where((n) => !n.isRead)
                  .length;
              if (unreadCount == 0) return SizedBox.shrink();
              return TextButton(
                onPressed: () async {
                  for (var notification in notificationService.notifications) {
                    if (!notification.isRead) {
                      await notificationService.markAsRead(notification.id);
                    }
                  }
                },
                child: Text(loc.markAllRead),
              );
            },
          ),
        ],
      ),
      body: Consumer<NotificationService>(
        builder: (context, notificationService, child) {
          if (notificationService.isLoading) {
            return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
          }

          if (notificationService.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_none, size: 64, color: theme.iconTheme.color),
                  SizedBox(height: 16),
                  Text(
                    loc.noNotifications,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.iconTheme.color?.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: EdgeInsets.all(16),
            itemCount: notificationService.notifications.length,
            itemBuilder: (context, index) {
              final notification = notificationService.notifications[index];
              return Card(
                margin: EdgeInsets.only(bottom: 12),
                color: notification.isRead ? theme.cardColor : theme.colorScheme.primary.withOpacity(0.08),
                child: ListTile(
                  leading: Icon(
                    _getNotificationIcon(notification.type),
                    color: theme.colorScheme.primary,
                  ),
                  title: Text(
                    notification.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
                      color: theme.textTheme.bodyLarge?.color,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 4),
                      Text(notification.message, style: theme.textTheme.bodyMedium),
                      SizedBox(height: 4),
                      Text(
                        _formatDate(notification.createdAt),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.iconTheme.color?.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                  trailing: !notification.isRead
                      ? Icon(Icons.circle, size: 8, color: theme.colorScheme.primary)
                      : null,
                  onTap: () async {
                    if (!notification.isRead) {
                      await notificationService.markAsRead(notification.id);
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'new_order':
        return Icons.shopping_bag;
      case 'delivery':
        return Icons.local_shipping;
      case 'profit':
        return Icons.attach_money;
      case 'review':
        return Icons.star;
      default:
        return Icons.notifications;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}
