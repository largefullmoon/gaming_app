import 'dart:async';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/app_models.dart' hide NotificationModel;
import '../utils/storage_utils.dart';
import '../utils/date_time_parser.dart';
import 'auth_service.dart';
import 'chat_service.dart';
import 'user_service.dart';
import 'notification_service.dart' show NotificationService, NotificationModel;

class SocketService extends ChangeNotifier {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  IO.Socket? _socket;
  bool _isConnected = false;
  bool _isConnecting = false;
  String? _token;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 3;
  Timer? _reconnectTimer;
  final AuthService _authService = AuthService();
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();
  final NotificationService _notificationService = NotificationService();

  bool get isConnected => _isConnected;

  void connect() {
    // Prevent multiple simultaneous connection attempts
    if (_isConnecting) {
      debugPrint('Socket connection already in progress');
      return;
    }

    // If already connected, ensure listeners are set up and return
    if (_socket != null && _isConnected) {
      debugPrint('Socket already connected, ensuring listeners are set up');
      // Ensure listeners are set up even if already connected
      if (_socket != null) {
        _setupEventListeners();
      }
      return;
    }

    if (!_authService.isAuthenticated) {
      debugPrint('User not authenticated, cannot connect to socket');
      return;
    }

    // Reset reconnect attempts if manually connecting
    _reconnectAttempts = 0;
    _isConnecting = true;

    // Load JWT for socket authentication (same as web)
    StorageUtils.getToken().then((token) {
      if (token == null || token.isEmpty) {
        debugPrint('No token available for socket connection');
        _isConnecting = false;
        return;
      }

      _token = token;

      try {
        // Disconnect and dispose existing socket if any
        if (_socket != null) {
          try {
            _socket!.disconnect();
            _socket!.dispose();
          } catch (e) {
            debugPrint('Error disposing old socket: $e');
          }
          _socket = null;
        }

        debugPrint('Creating socket connection to: ${ApiConfig.SOCKET_URL}');

        // Match web version configuration EXACTLY - simple and clean
        // Web version: io(import.meta.env.VITE_API_URL, { auth: { token }, transports: ['websocket', 'polling'] })
        // In JavaScript, io() auto-connects by default. In Flutter, we need enableAutoConnect() for the same behavior.
        _socket = IO.io(
          ApiConfig.SOCKET_URL,
          IO.OptionBuilder()
              .setTransports(['websocket', 'polling'])
              .enableAutoConnect() // Auto-connect like JavaScript version
              .setAuth({
                'token': token,
              })
              .build(),
        );

        // Set up event listeners (socket will auto-connect like web version)
        _setupEventListeners();
        _isConnecting = false;
      } catch (e) {
        debugPrint('Error creating socket: $e');
        _isConnecting = false;
        _handleConnectionFailure();
      }
    }).catchError((error) {
      debugPrint('Error getting token for socket: $error');
      _isConnecting = false;
      _handleConnectionFailure();
    });
  }

  void _handleConnectionFailure() {
    _reconnectAttempts++;
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      debugPrint('Max socket reconnection attempts reached. Stopping reconnection.');
      _reconnectAttempts = 0;
      return;
    }

    // Exponential backoff: 2s, 4s, 8s
    final delay = Duration(seconds: 2 * (1 << (_reconnectAttempts - 1)));
    debugPrint('Scheduling socket reconnection in ${delay.inSeconds}s (attempt $_reconnectAttempts/$_maxReconnectAttempts)');
    
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(delay, () {
      if (!_isConnected && !_isConnecting) {
        connect();
      }
    });
  }

  void _setupEventListeners() {
    if (_socket == null) {
      debugPrint('Cannot setup event listeners: socket is null');
      return;
    }

    // Remove existing listeners to avoid duplicates (socket.io allows multiple listeners)
    // Note: socket_io_client doesn't have removeAllListeners, so we'll just add new ones
    // Multiple listeners are fine, they'll all fire

    _socket!.on('connect', (_) {
      debugPrint('Socket connected successfully');
      _isConnected = true;
      _reconnectAttempts = 0;
      _isConnecting = false;
      notifyListeners();

      // Authenticate like web client (server expects authenticate event)
      final token = _token;
      if (token != null && token.isNotEmpty) {
        debugPrint('Sending authenticate event with token');
        _socket!.emit('authenticate', {'token': token});
      } else {
        debugPrint('Warning: No token available for authentication');
      }
    });

    _socket!.on('authenticated', (data) {
      debugPrint('Socket authenticated: $data');
      
      // Join user room after authentication
      if (_authService.currentUser != null) {
        _socket!.emit('join_user_room', {
          'user_id': _authService.currentUser!.id,
        });
      }
    });

    _socket!.on('disconnect', (reason) {
      debugPrint('Socket disconnected: $reason');
      _isConnected = false;
      notifyListeners();
    });

    _socket!.on('connect_error', (error) {
      // Only log first error and every 10th error to reduce spam
      if (_reconnectAttempts == 0 || _reconnectAttempts % 10 == 0) {
        debugPrint('Socket connection error (attempt $_reconnectAttempts): $error');
      }
      _isConnected = false;
      _isConnecting = false;
      
      // The socket.io client will handle reconnection automatically
      // We just need to track the state
      notifyListeners();
    });

    // Handle socket error events (like "Chat not found")
    _socket!.on('error', (error) {
      try {
        if (error is Map) {
          final errorMap = error.cast<String, dynamic>();
          final message = errorMap['message']?.toString() ?? error.toString();
          debugPrint('Socket error event: $message');
          
          // Handle specific errors
          if (message.contains('Chat not found')) {
            debugPrint('Warning: Attempted to join chat that does not exist');
            // Don't crash, just log - the chat might not be created yet
          } else {
            debugPrint('Socket error: $error');
          }
        } else {
          debugPrint('Socket error: $error');
        }
      } catch (e) {
        debugPrint('Error parsing socket error: $e');
      }
    });

    _socket!.on('reconnect_attempt', (attempt) {
      _reconnectAttempts = attempt;
      // Only log first attempt and every 5th attempt to reduce spam
      if (attempt == 1 || attempt % 5 == 0) {
        debugPrint('Socket reconnection attempt: $attempt');
      }
    });

    _socket!.on('reconnect_failed', (_) {
      debugPrint('Socket reconnection failed after all attempts');
      _isConnected = false;
      _isConnecting = false;
      _reconnectAttempts = 0;
      notifyListeners();
    });

    _socket!.on('reconnect', (attempt) {
      debugPrint('Socket reconnected after $attempt attempts');
      _isConnected = true;
      _reconnectAttempts = 0;
      
      // Re-authenticate after reconnection
      final token = _token;
      if (token != null && token.isNotEmpty) {
        _socket!.emit('authenticate', {'token': token});
      }
      
      // Re-join user room
      if (_authService.currentUser != null) {
        _socket!.emit('join_user_room', {
          'user_id': _authService.currentUser!.id,
        });
      }
      
      notifyListeners();
    });

    // Chat events - match web version message structure exactly
    void handleIncomingMessage(dynamic data) {
      try {
        debugPrint('Received socket message event: $data');
        
        if (data is! Map) {
          debugPrint('Received non-map message data: $data');
          return;
        }
        final m = data.cast<String, dynamic>();

        // Match web version: message.chat_id, message.sender_id, message.text, message.created_at
        final chatId = (m['chat_id'] ?? m['chatId'] ?? '').toString();
        if (chatId.isEmpty) {
          debugPrint('Received message with empty chat_id: $m');
          return;
        }

        final senderId = (m['sender_id'] ?? m['senderId'] ?? '').toString();
        final myId = _authService.currentUser?.id;
        
        // Avoid double-adding our own message (we already add on HTTP send)
        if (myId != null && myId.isNotEmpty && senderId == myId) {
          debugPrint('Ignoring own message from socket (senderId: $senderId, myId: $myId)');
          return;
        }

        // Match web version: message.text (not content or message)
        final content = (m['text'] ?? m['content'] ?? m['message'] ?? '').toString();
        if (content.isEmpty) {
          debugPrint('Received message with empty content: $m');
          return;
        }

        // Match web version: message.created_at
        final createdAtRaw = m['created_at'] ?? m['timestamp'] ?? m['createdAt'];
        final ts = createdAtRaw != null 
            ? DateTimeParser.parse(createdAtRaw)
            : DateTime.now();
        
        final isRead = m['read'] == true || m['is_read'] == true || m['isRead'] == true;

        final message = Message(
          id: (m['id'] ?? m['_id'] ?? DateTime.now().millisecondsSinceEpoch.toString()).toString(),
          chatId: chatId,
          senderId: senderId,
          content: content,
          messageType: (m['message_type'] ?? m['messageType'] ?? 'text').toString(),
          timestamp: ts,
          isRead: isRead,
          metadata: m,
        );

        debugPrint('Adding real-time message to chat $chatId from sender $senderId: ${message.content.substring(0, message.content.length > 50 ? 50 : message.content.length)}...');
        _chatService.addMessageToChat(chatId, message);
        
        // Also update the chat list's last message (like web version)
        _chatService.updateChatLastMessage(chatId, content, ts);
      } catch (e) {
        debugPrint('Error handling new message: $e');
        debugPrint('Message data was: $data');
      }
    }

    // Server may emit either `new_message` or `message`
    // Set up listeners for both event names
    _socket!.on('new_message', handleIncomingMessage);
    _socket!.on('message', handleIncomingMessage);
    debugPrint('Socket message listeners set up for events: new_message, message');

    _socket!.on('message_read', (data) {
      try {
        final chatId = data['chat_id'];
        if (chatId != null) {
          _chatService.markChatAsRead(chatId);
        }
      } catch (e) {
        debugPrint('Error handling message read: $e');
      }
    });

    // Notification events - match web version exactly
    // Web version uses normalizeNotification and pushNotification
    _socket!.on('notifications', (notificationsList) {
      try {
        if (notificationsList is List) {
          final notifications = <NotificationModel>[];
          for (final n in notificationsList) {
            try {
              // Normalize like web version
              final normalized = _normalizeNotification(n);
              if (normalized == null) continue;
              // Use NotificationModel from notification_service.dart (same as NotificationService uses)
              final notification = NotificationModel.fromJson(normalized);
              if (notification.id.isNotEmpty) {
                notifications.add(notification);
              }
            } catch (e) {
              debugPrint('Error parsing notification: $e');
            }
          }
          
          // Match web version: setNotifications(normalized) - replace all
          _notificationService.setNotifications(notifications);
          
          debugPrint('Loaded ${notifications.length} notifications from socket');
        }
      } catch (e) {
        debugPrint('Error handling notifications list: $e');
      }
    });

    _socket!.on('notification', (data) {
      _pushNotification(data);
    });

    _socket!.on('new_notification', (data) {
      _pushNotification(data);
    });

    _socket!.on('unread_count_update', (data) {
      try {
        if (data is Map && data['unread_count'] != null) {
          // Match web version: setUnreadCount(data.unread_count)
          final unreadCount = data['unread_count'] is int 
              ? data['unread_count'] as int
              : int.tryParse(data['unread_count'].toString()) ?? 0;
          debugPrint('Unread count update: $unreadCount');
          // Note: NotificationService calculates unread count from notifications list
          // So we don't need to set it separately, it's calculated automatically
        }
      } catch (e) {
        debugPrint('Error handling unread count update: $e');
      }
    });

    _socket!.on('chat_unread_count', (data) {
      try {
        if (data is Map && data['unread_count'] != null) {
          // Match web version: setChatUnreadCount(data.unread_count)
          final chatUnreadCount = data['unread_count'] is int 
              ? data['unread_count'] as int
              : int.tryParse(data['unread_count'].toString()) ?? 0;
          debugPrint('Chat unread count: $chatUnreadCount');
          // Update chat unread counts in ChatService if needed
        }
      } catch (e) {
        debugPrint('Error handling chat unread count: $e');
      }
    });

    // Order events
    _socket!.on('order_status_update', (data) {
      try {
        final orderId = data['order_id'];
        final status = data['status'];
        
        // Update order status in user service
        final orderIndex = _userService.orders.indexWhere((o) => o.id == orderId);
        if (orderIndex != -1) {
          final updatedOrder = Order(
            id: _userService.orders[orderIndex].id,
            orderNumber: _userService.orders[orderIndex].orderNumber,
            productName: _userService.orders[orderIndex].productName,
            productImage: _userService.orders[orderIndex].productImage,
            status: status,
            totalAmount: _userService.orders[orderIndex].totalAmount,
            createdAt: _userService.orders[orderIndex].createdAt,
            sellerName: _userService.orders[orderIndex].sellerName,
            buyerName: _userService.orders[orderIndex].buyerName,
            traderProfit: _userService.orders[orderIndex].traderProfit,
            items: _userService.orders[orderIndex].items,
          );
          _userService.orders[orderIndex] = updatedOrder;
          _userService.notifyListeners();
        }
      } catch (e) {
        debugPrint('Error handling order status update: $e');
      }
    });

    // User presence events
    _socket!.on('user_online', (data) {
      debugPrint('User came online: ${data['user_id']}');
    });

    _socket!.on('user_offline', (data) {
      debugPrint('User went offline: ${data['user_id']}');
    });
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempts = 0;
    _isConnecting = false;
    
    if (_socket != null) {
      _socket!.disconnect();
      _socket!.dispose();
      _socket = null;
      _isConnected = false;
      notifyListeners();
    }
  }

  void joinChatRoom(String chatId) {
    if (_isConnected && _socket != null) {
      // Match web version exactly: socket.emit('join_chat', { chat_id: selectedChat.id })
      debugPrint('Emitting join_chat with chat_id: $chatId');
      _socket!.emit('join_chat', {'chat_id': chatId});
    } else {
      debugPrint('Cannot join chat room: socket not connected. ChatId: $chatId');
    }
  }

  void leaveChatRoom(String chatId) {
    if (_isConnected && _socket != null) {
      // Match web version: socket.emit('leave_chat', { chat_id })
      debugPrint('Leaving chat room: $chatId');
      _socket!.emit('leave_chat', {'chat_id': chatId});
    }
  }

  void sendMessage({
    required String chatId,
    required String content,
    String messageType = 'text',
    Map<String, dynamic>? metadata,
  }) {
    if (_isConnected && _socket != null) {
      // Match web version: socket.emit('send_message', { chat_id, message })
      // Note: Web version also sends message_id after HTTP response, but we'll send basic format
      _socket!.emit('send_message', {
        'chat_id': chatId,
        'message': content,
      });
    }
  }

  void markMessageAsRead(String chatId, String messageId) {
    if (_isConnected && _socket != null) {
      _socket!.emit('mark_message_read', {
        'chat_id': chatId,
        'message_id': messageId,
      });
    }
  }

  void sendTypingIndicator(String chatId, bool isTyping) {
    if (_isConnected && _socket != null) {
      // Match web version: socket.emit('typing_start', { chat_id }) or 'typing_stop'
      if (isTyping) {
        _socket!.emit('typing_start', {'chat_id': chatId});
      } else {
        _socket!.emit('typing_stop', {'chat_id': chatId});
      }
    }
  }

  void markNotificationAsRead(String notificationId) {
    if (_isConnected && _socket != null) {
      // Match web version: socket.emit('mark_notification_read', { notification_id })
      _socket!.emit('mark_notification_read', {'notification_id': notificationId});
    }
  }

  void markAllNotificationsAsRead() {
    if (_isConnected && _socket != null) {
      // Match web version: socket.emit('mark_all_notifications_read')
      _socket!.emit('mark_all_notifications_read');
    }
  }

  // Helper method to handle authentication changes
  void handleAuthChange() {
    if (_authService.isAuthenticated) {
      connect();
    } else {
      disconnect();
    }
  }

  // Normalize notification like web version
  Map<String, dynamic>? _normalizeNotification(dynamic n) {
    if (n == null) return null;
    if (n is! Map) return null;
    
    final map = n.cast<String, dynamic>();
    return {
      'id': map['id'] ?? map['_id'],
      'recipient_id': map['recipient_id'],
      'type': map['notification_type'] ?? map['type'],
      'notification_type': map['notification_type'] ?? map['type'],
      'title': map['title'] ?? '',
      'message': map['message'] ?? '',
      'data': map['data'] ?? {},
      'isRead': map['isRead'] is bool ? map['isRead'] : (map['is_read'] == true),
      'is_read': map['is_read'] is bool ? map['is_read'] : (map['isRead'] == true),
      'timestamp': map['timestamp'] ?? map['created_at'],
      'created_at': map['created_at'] ?? map['timestamp'],
    };
  }

  // Push notification like web version
  void _pushNotification(dynamic incoming) {
    try {
      final normalized = _normalizeNotification(incoming);
      if (normalized == null || normalized['id'] == null) {
        debugPrint('Invalid notification data: $incoming');
        return;
      }

      final notification = NotificationModel.fromJson(normalized);
      if (notification.id.isEmpty) {
        debugPrint('Notification has empty id, skipping');
        return;
      }

      // Dedupe by id (like web version)
      final exists = _notificationService.notifications.any((n) => n.id == notification.id);
      if (exists) {
        debugPrint('Notification ${notification.id} already exists, skipping');
        return;
      }

      // Add to beginning of list (like web version)
      _notificationService.addNotification(notification);
      
      debugPrint('Added real-time notification: ${notification.title} - ${notification.message}');
    } catch (e) {
      debugPrint('Error pushing notification: $e');
      debugPrint('Notification data was: $incoming');
    }
  }
}
