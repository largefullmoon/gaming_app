import 'package:flutter/foundation.dart';
import '../models/app_models.dart';
import '../models/paginated_response.dart';
import '../utils/date_time_parser.dart';
import 'http_service.dart';

class ChatService extends ChangeNotifier {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  final HttpService _httpService = HttpService();
  
  List<Chat> _chats = [];
  Map<String, List<Message>> _messages = {};
  bool _isLoading = false;

  List<Chat> get chats => _chats;
  bool get isLoading => _isLoading;
  int get totalUnreadMessages => _chats.fold(0, (sum, chat) => sum + chat.unreadCount);

  List<Message> getMessagesForChat(String chatId) {
    return _messages[chatId] ?? [];
  }

  Future<List<Chat>> getChats() async {
    try {
      final response = await _httpService.get('/api/user/chat/conversations');
      final conversations = response.data['conversations'] as List;
      
      _chats = conversations.map((item) {
        return Chat(
          id: (item['id'] ?? item['_id'] ?? '').toString(),
          otherPartyId: (item['other_user'] is Map
                  ? (item['other_user']['id'] ?? item['other_user']['_id'])
                  : '')!
              .toString(),
          otherPartyName: (item['other_user'] is Map ? item['other_user']['name'] : '')
              .toString(),
          chatType: 'user',
          lastMessage: item['last_message']?['text'],
          lastMessageTime: item['last_message']?['created_at'] != null
              ? DateTimeParser.parse(item['last_message']['created_at'])
              : null,
          unreadCount: item['unread_count'] ?? 0,
          updatedAt: DateTimeParser.parse(
            item['updated_at'] ?? DateTime.now().toIso8601String(),
          ),
        );
      }).toList();
      
      notifyListeners();
      return _chats;
    } catch (e) {
      print('Error in getChats: $e');
      rethrow;
    }
  }

  Future<List<Chat>> getTraderChats() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final response = await _httpService.get('/api/trader/chats');
      
      // Handle response - could be List directly or wrapped
      List<dynamic> chatList;
      if (response.data is List) {
        chatList = response.data as List;
      } else if (response.data is Map && response.data['chats'] is List) {
        chatList = response.data['chats'] as List;
      } else if (response.data is Map && response.data['data'] is List) {
        chatList = response.data['data'] as List;
      } else {
        chatList = [];
      }
      
      _chats = chatList
          .map((item) {
            if (item is Map<String, dynamic>) {
              return _parseTraderChat(item);
            } else {
              // Try to convert if it's not already a Map
              return _parseTraderChat(Map<String, dynamic>.from(item));
            }
          })
          .toList();
      
      _isLoading = false;
      notifyListeners();
      return _chats;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Chat _parseTraderChat(Map<String, dynamic> json) {
    // Extract buyer information
    final buyer = json['buyer'] as Map<String, dynamic>? ?? {};
    final buyerNameRaw = buyer['name'];
    String buyerName = '';
    
    if (buyerNameRaw != null) {
      final nameStr = buyerNameRaw.toString().trim();
      // Only use the name if it's not empty and not "null" string
      if (nameStr.isNotEmpty && nameStr.toLowerCase() != 'null') {
        buyerName = nameStr;
      }
    }
    
    // Use buyer name, fallback to "Unknown User" if empty
    final otherPartyName = buyerName.isNotEmpty 
        ? buyerName 
        : 'Unknown User';
    
    final buyerId = buyer['id']?.toString() ?? json['user_id']?.toString() ?? '';
    
    // Extract last message - handle both empty string and null
    String? lastMessage;
    final lastMsgRaw = json['lastMessage'];
    if (lastMsgRaw != null) {
      final msgStr = lastMsgRaw.toString().trim();
      if (msgStr.isNotEmpty && msgStr.toLowerCase() != 'null') {
        lastMessage = msgStr;
      }
    }
    
    // Parse dates
    DateTime? lastMessageTime;
    final lastMsgTime = json['lastMessageTime'];
    if (lastMsgTime != null) {
      final timeStr = lastMsgTime.toString().trim();
      if (timeStr.isNotEmpty && timeStr.toLowerCase() != 'null') {
        try {
          lastMessageTime = DateTimeParser.parse(timeStr);
        } catch (e) {
          lastMessageTime = null;
        }
      }
    }
    
    final updatedAt = json['updated_at'] != null 
        ? DateTimeParser.parse(json['updated_at'])
        : (json['created_at'] != null 
            ? DateTimeParser.parse(json['created_at'])
            : DateTime.now());

    return Chat(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      otherPartyId: buyerId,
      otherPartyName: otherPartyName,
      chatType: 'trader',
      lastMessage: lastMessage,
      lastMessageTime: lastMessageTime,
      unreadCount: json['unread_count'] is int 
          ? json['unread_count'] as int 
          : (int.tryParse(json['unread_count']?.toString() ?? '0') ?? 0),
      updatedAt: updatedAt,
    );
  }

  Future<PaginatedResponse<Message>> getChatMessages(
    String chatId, {
    int? page,
    int? limit,
    bool fetchAll = false, // New parameter to fetch all messages
    bool isTrader = false, // New parameter to use trader endpoint
  }) async {
    try {
      String endpoint;
      Map<String, dynamic> queryParams = {};
      
      if (isTrader) {
        // Use trader endpoint without pagination (like web version)
        endpoint = '/api/trader/chats/$chatId/messages';
        // Don't send page/limit params for trader - fetch all messages
      } else {
        // User endpoint
        endpoint = '/api/user/chat/$chatId/messages';
        if (fetchAll) {
          // Fetch all messages - don't send pagination params
        } else {
          // Use pagination
          queryParams['page'] = page ?? 1;
          queryParams['limit'] = limit ?? 50;
        }
      }

      final response = await _httpService.get(
        endpoint,
        queryParameters: queryParams.isEmpty ? null : queryParams.cast<String, dynamic>(),
      );

      // Handle different response formats
      List<dynamic> messagesList = [];
      if (response.data is List) {
        // Trader endpoint returns array directly
        messagesList = response.data as List;
      } else if (response.data is Map) {
        // User endpoint returns { messages: [...] }
        messagesList = response.data['messages'] as List? ?? [];
      }

      final messages = messagesList.map((item) {
        return Message(
          id: (item['id'] ?? item['_id'] ?? '').toString(),
          chatId: chatId,
          senderId: (item['sender_id'] ?? item['sender'] ?? '').toString(),
          content: (item['text'] ?? item['message'] ?? '').toString(),
          messageType: (item['message_type'] ?? 'text').toString(),
          timestamp: DateTimeParser.parse(
            item['created_at'] ?? item['timestamp'] ?? DateTime.now().toIso8601String(),
          ),
          isRead: item['read'] == true || item['is_read'] == true || item['isRead'] == true,
          metadata: item is Map<String, dynamic> 
              ? item 
              : (item is Map 
                  ? Map<String, dynamic>.from(item) 
                  : null),
        );
      }).toList();

      // Sort messages by timestamp (oldest first)
      messages.sort((a, b) => a.timestamp.compareTo(b.timestamp));

      final paginatedResponse = PaginatedResponse<Message>(
        data: messages,
        total: messages.length,
        page: page ?? 1,
        totalPages: 1,
        hasNextPage: false,
        hasPrevPage: false,
      );

      // Always replace messages (since we're fetching all)
      _messages[chatId] = messages;
      
      notifyListeners();
      return paginatedResponse;
    } catch (e) {
      print('Error getting chat messages: $e');
      rethrow;
    }
  }

  Future<Message> sendMessage({
    required String chatId,
    required String content,
    String messageType = 'text',
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final response = await _httpService.post('/api/user/chat/$chatId/send', data: {
        'message': content,
      });

      final messageData = response.data['message'];
      final message = Message(
        id: messageData['id'] ?? '',
        chatId: chatId,
        senderId: messageData['sender_id'] ?? '',
        content: messageData['text'] ?? '',
        messageType: 'text',
        timestamp: DateTimeParser.parse(
          messageData['created_at'] ?? DateTime.now().toIso8601String(),
        ),
        isRead: messageData['read'] ?? false,
        metadata: null,
      );
      
      // Add to local messages
      if (_messages[chatId] == null) {
        _messages[chatId] = [];
      }
      _messages[chatId]!.add(message);
      
      // Update chat's last message
      final chatIndex = _chats.indexWhere((c) => c.id == chatId);
      if (chatIndex != -1) {
        _chats[chatIndex] = Chat(
          id: _chats[chatIndex].id,
          otherPartyId: _chats[chatIndex].otherPartyId,
          otherPartyName: _chats[chatIndex].otherPartyName,
          chatType: _chats[chatIndex].chatType,
          lastMessage: content,
          lastMessageTime: message.timestamp,
          unreadCount: _chats[chatIndex].unreadCount,
          updatedAt: message.timestamp,
        );
      }
      
      notifyListeners();
      return message;
    } catch (e) {
      print('Error sending message: $e');
      rethrow;
    }
  }

  Future<Chat> createOrGetChat({
    required String otherPartyId,
    required String adId,
  }) async {
    try {
      final response = await _httpService.post('/api/user/chat/start', data: {
        'other_user_id': otherPartyId,
        'product_id': adId,
      });

      final chatId = response.data['chat_id'];
      
      // Refresh chats to get the new chat with proper details
      await getChats();
      
      // Find and return the chat
      final chat = _chats.firstWhere(
        (c) => c.id == chatId,
        orElse: () => Chat(
          id: chatId,
          otherPartyId: otherPartyId,
          otherPartyName: '',
          chatType: 'user',
          unreadCount: 0,
          updatedAt: DateTime.now(),
        ),
      );
      
      return chat;
    } catch (e) {
      print('Error creating/getting chat: $e');
      rethrow;
    }
  }

  Future<void> markChatAsRead(String chatId) async {
    try {
      // Keep legacy endpoint for compatibility with older chat model.
      // NOTE: Web client does not need this; fetching messages marks as read server-side.
      await _httpService.put('/api/user/chats/$chatId/read');
      
      // Update local state
      final chatIndex = _chats.indexWhere((c) => c.id == chatId);
      if (chatIndex != -1) {
        _chats[chatIndex] = Chat(
          id: _chats[chatIndex].id,
          otherPartyId: _chats[chatIndex].otherPartyId,
          otherPartyName: _chats[chatIndex].otherPartyName,
          chatType: _chats[chatIndex].chatType,
          lastMessage: _chats[chatIndex].lastMessage,
          lastMessageTime: _chats[chatIndex].lastMessageTime,
          unreadCount: 0,
          updatedAt: _chats[chatIndex].updatedAt,
        );
        notifyListeners();
      }
    } catch (e) {
      // Do not crash chat UI for read-state failures.
      if (kDebugMode) {
        debugPrint('markChatAsRead failed: $e');
      }
    }
  }

  void addMessageToChat(String chatId, Message message) {
    if (_messages[chatId] == null) {
      _messages[chatId] = [];
    }
    
    // Check if message already exists (avoid duplicates)
    final exists = _messages[chatId]!.any((m) => m.id == message.id);
    if (exists) {
      debugPrint('Message ${message.id} already exists in chat $chatId, skipping');
      return;
    }
    
    _messages[chatId]!.add(message);
    
    // Update chat's last message and unread count (like web version)
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      final currentChat = _chats[chatIndex];
      // Only increment unread if message is not read
      // (We can't easily check if it's from other user without AuthService, 
      // but unread messages should increment unread count)
      final shouldIncrementUnread = !message.isRead;
      
      _chats[chatIndex] = Chat(
        id: currentChat.id,
        otherPartyId: currentChat.otherPartyId,
        otherPartyName: currentChat.otherPartyName,
        chatType: currentChat.chatType,
        lastMessage: message.content,
        lastMessageTime: message.timestamp,
        unreadCount: shouldIncrementUnread ? currentChat.unreadCount + 1 : currentChat.unreadCount,
        updatedAt: message.timestamp,
      );
    }
    
    notifyListeners();
  }

  void updateChatLastMessage(String chatId, String lastMessage, DateTime lastMessageTime) {
    final chatIndex = _chats.indexWhere((c) => c.id == chatId);
    if (chatIndex != -1) {
      final currentChat = _chats[chatIndex];
      _chats[chatIndex] = Chat(
        id: currentChat.id,
        otherPartyId: currentChat.otherPartyId,
        otherPartyName: currentChat.otherPartyName,
        chatType: currentChat.chatType,
        lastMessage: lastMessage,
        lastMessageTime: lastMessageTime,
        unreadCount: currentChat.unreadCount,
        updatedAt: lastMessageTime,
      );
      
      // Sort chats by updated_at (most recent first) like web version
      _chats.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      
      notifyListeners();
    }
  }

  void clearChatData() {
    _chats.clear();
    _messages.clear();
    notifyListeners();
  }
}
