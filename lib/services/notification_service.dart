import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../config/api_config.dart';
import '../utils/storage_utils.dart';

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type;
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic>? data;
  final String? senderId; // Add senderId property

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    required this.isRead,
    this.data,
    this.senderId, // Add senderId parameter
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    try {
      DateTime parseDate(dynamic dateValue) {
        if (dateValue == null) return DateTime.now();
        if (dateValue is String) {
          try {
            return DateTime.parse(dateValue);
          } catch (e) {
            return DateTime.now();
          }
        }
        if (dateValue is int) {
          try {
            return DateTime.fromMillisecondsSinceEpoch(dateValue);
          } catch (e) {
            return DateTime.now();
          }
        }
        return DateTime.now();
      }

      return NotificationModel(
        id: (json['_id']?.toString() ?? json['id']?.toString() ?? '').trim(),
        title: (json['title']?.toString() ?? '').trim(),
        message: (json['message']?.toString() ?? '').trim(),
        type: (json['type']?.toString() ?? 'general').trim(),
        createdAt: parseDate(json['created_at']),
        isRead: json['is_read'] == true || json['is_read'] == 'true' || json['is_read'] == 1,
        data: json['data'] is Map<String, dynamic> ? json['data'] : null,
        senderId: json['sender_id']?.toString().trim() ?? json['senderId']?.toString().trim(),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error parsing NotificationModel: $e');
        print('JSON data: $json');
      }
      // Return a default notification model if parsing fails
      return NotificationModel(
        id: '',
        title: 'Error loading notification',
        message: 'Failed to parse notification data',
        type: 'error',
        createdAt: DateTime.now(),
        isRead: false,
      );
    }
  }
}

class NotificationService extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  List<NotificationModel> _messages = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<NotificationModel> get notifications => _notifications;
  
  // Method to add notification from socket (for real-time updates)
  void addNotification(NotificationModel notification) {
    // Dedupe by id
    final exists = _notifications.any((n) => n.id == notification.id);
    if (!exists) {
      _notifications.insert(0, notification);
      notifyListeners();
    }
  }
  
  // Method to set all notifications from socket (for initial sync)
  void setNotifications(List<NotificationModel> notifications) {
    _notifications = notifications;
    notifyListeners();
  }
  List<NotificationModel> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get error => _errorMessage; // Add error getter as alias

  // Load notifications from backend
  Future<void> loadNotifications() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/notifications'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Handle different response formats
        List<dynamic> notificationsList = [];
        if (data is Map<String, dynamic>) {
          if (data.containsKey('notifications')) {
            notificationsList = data['notifications'] as List? ?? [];
          } else if (data.containsKey('data')) {
            notificationsList = data['data'] as List? ?? [];
          } else {
            // If the response is a map but doesn't have expected keys, treat as empty
            notificationsList = [];
          }
        } else if (data is List) {
          notificationsList = data;
        }
        
        _notifications = [];
        for (int i = 0; i < notificationsList.length; i++) {
          try {
            final item = notificationsList[i];
            if (item is Map<String, dynamic>) {
              final notification = NotificationModel.fromJson(item);
              if (notification.id.isNotEmpty) {
                _notifications.add(notification);
              }
            }
          } catch (e) {
            if (kDebugMode) {
              print('Error parsing notification at index $i: $e');
              print('Item data: ${notificationsList[i]}');
            }
            // Continue with next item instead of breaking
          }
        }
            
        _notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else {
        final error = json.decode(response.body);
        throw Exception(error['msg'] ?? 'Failed to load notifications');
      }
    } catch (e) {
      _errorMessage = e.toString();
      if (kDebugMode) {
        print('Error loading notifications: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load messages from backend
  Future<void> loadMessages() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await StorageUtils.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/chat/conversations'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Backend returns: { conversations: [...], total: N }
        List<dynamic> messagesList = [];
        if (data is Map<String, dynamic>) {
          if (data.containsKey('conversations')) {
            messagesList = data['conversations'] as List? ?? [];
          } else if (data.containsKey('chats')) {
            // Fallback legacy key
            messagesList = data['chats'] as List? ?? [];
          } else if (data.containsKey('data')) {
            messagesList = data['data'] as List? ?? [];
          }
        } else if (data is List) {
          // Fallback if backend returns a raw list
          messagesList = data;
        }
        
        _messages = [];
        for (int i = 0; i < messagesList.length; i++) {
          try {
            final item = messagesList[i];
            if (item is Map<String, dynamic>) {
              // Safely extract nested data
              String getUserName(dynamic userObj) {
                if (userObj is Map<String, dynamic>) {
                  return userObj['name']?.toString() ?? 'Unknown User';
                }
                return 'Unknown User';
              }

              String getLastMessage(dynamic msgObj) {
                if (msgObj is Map<String, dynamic>) {
                  return msgObj['text']?.toString() ??
                      msgObj['content']?.toString() ??
                      'No messages';
                }
                return 'No messages';
              }

              final messageNotification = NotificationModel.fromJson({
                // IMPORTANT: Prefer `id` (used by chat endpoints), fallback to `_id`
                'id': item['id']?.toString() ?? item['_id']?.toString() ?? 'msg_$i',
                'title': getUserName(item['other_user']),
                'message': getLastMessage(item['last_message']),
                'type': 'message',
                'created_at': item['updated_at'] ?? item['created_at'],
                'is_read': (item['unread_count'] ?? 0) == 0,
                'data': item,
                'senderId': item['other_user'] is Map
                    ? (item['other_user']['id']?.toString() ??
                        item['other_user']['_id']?.toString())
                    : null,
              });
              
              if (messageNotification.id.isNotEmpty) {
                _messages.add(messageNotification);
              }
            }
          } catch (e) {
            if (kDebugMode) {
              print('Error parsing message at index $i: $e');
              print('Item data: ${messagesList[i]}');
            }
            // Continue with next item instead of breaking
          }
        }
            
        _messages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else {
        final error = json.decode(response.body);
        throw Exception(error['msg'] ?? 'Failed to load messages');
      }
    } catch (e) {
      _errorMessage = e.toString();
      if (kDebugMode) {
        print('Error loading messages: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mark notification as read
  Future<bool> markAsRead(String notificationId) async {
    try {
      final token = await StorageUtils.getToken();
      if (token == null) return false;

      final response = await http.put(
        Uri.parse('${ApiConfig.API_BASE_URL}/user/notifications/$notificationId/read'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        // Update local state
        final index = _notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          _notifications[index] = NotificationModel(
            id: _notifications[index].id,
            title: _notifications[index].title,
            message: _notifications[index].message,
            type: _notifications[index].type,
            createdAt: _notifications[index].createdAt,
            isRead: true,
            data: _notifications[index].data,
          );
          notifyListeners();
        }
        return true;
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('Error marking notification as read: $e');
      }
      return false;
    }
  }

  // Get unread count
  int get unreadNotificationCount => _notifications.where((n) => !n.isRead).length;
  int get unreadMessageCount => _messages.where((m) => !m.isRead).length;
}