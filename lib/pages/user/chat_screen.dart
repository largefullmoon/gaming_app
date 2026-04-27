import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/chat_service.dart';
import '../../services/auth_service.dart';
import '../../services/socket_service.dart';
import '../../models/app_models.dart';
import '../../l10n/app_localizations.dart';

class ChatScreen extends StatefulWidget {
  final String? chatId;
  final String? otherPartyName;
  final String? otherPartyId;
  final String? adId;
  final String? adTitle;
  final String? chatType; // 'user' or 'trader'

  const ChatScreen({
    Key? key,
    this.chatId,
    this.otherPartyName,
    this.otherPartyId,
    this.adId,
    this.adTitle,
    this.chatType,
  }) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  late ChatService _chatService;
  late AuthService _authService;
  late SocketService _socketService;
  
  String? _currentChatId;
  List<Message> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  bool _joinedRoom = false;

  @override
  void initState() {
    super.initState();
    _chatService = Provider.of<ChatService>(context, listen: false);
    _authService = Provider.of<AuthService>(context, listen: false);
    _socketService = Provider.of<SocketService>(context, listen: false);
    _currentChatId = widget.chatId;
    
    // Ensure socket is connected
    _ensureSocketConnected();
    
    // Listen for socket connection changes
    _socketService.addListener(_onSocketUpdate);
    
    // Listen for new messages
    _chatService.addListener(_onChatUpdate);
    
    // If opened without chatId, avoid infinite loading
    if (_currentChatId == null || _currentChatId!.trim().isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    // Load messages first to ensure chat exists, then join room
    _loadMessages().then((_) {
      // Only join room after messages are loaded (confirms chat exists)
      if (mounted) {
        _tryJoinRoom();
      }
    });
  }

  Future<void> _ensureSocketConnected() async {
    if (!_socketService.isConnected) {
      debugPrint('Socket not connected, connecting...');
      _socketService.connect();
      
      // Wait a bit for connection to establish
      await Future.delayed(Duration(milliseconds: 500));
      
      // Retry joining room after connection attempt
      if (mounted) {
        _tryJoinRoom();
      }
    }
  }

  void _onSocketUpdate() {
    // When socket state changes (connects/disconnects), try to join room
    if (_socketService.isConnected) {
      debugPrint('Socket connected, attempting to join chat room: $_currentChatId');
      _tryJoinRoom();
    } else {
      debugPrint('Socket disconnected, will retry when reconnected');
      _joinedRoom = false; // Reset so we can rejoin when connected
    }
  }

  void _tryJoinRoom() {
    final chatId = _currentChatId;
    if (!_joinedRoom &&
        chatId != null &&
        chatId.trim().isNotEmpty &&
        _socketService.isConnected) {
      debugPrint('Joining chat room: $chatId');
      _socketService.joinChatRoom(chatId);
      _joinedRoom = true;
    } else if (chatId != null && chatId.trim().isNotEmpty && !_socketService.isConnected) {
      debugPrint('Cannot join room: socket not connected. ChatId: $chatId');
    }
  }

  void _onChatUpdate() {
    if (mounted && _currentChatId != null) {
      setState(() {
        _messages = _chatService.getMessagesForChat(_currentChatId!);
      });
      // Auto scroll to bottom when new messages arrive
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
    }
  }

  @override
  void dispose() {
    _socketService.removeListener(_onSocketUpdate);
    if (_joinedRoom && _currentChatId != null) {
      _socketService.leaveChatRoom(_currentChatId!);
    }
    _chatService.removeListener(_onChatUpdate);
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    if (_currentChatId == null) return;
    
    try {
      setState(() => _isLoading = true);
      
      // Check if this is a trader chat (from trader panel)
      // If widget has a flag or we can detect from context, use trader endpoint
      final isTraderChat = widget.chatType == 'trader';
      
      // Fetch all messages without pagination for trader, or use pagination for user
      await _chatService.getChatMessages(
        _currentChatId!,
        fetchAll: isTraderChat, // Fetch all for trader
        isTrader: isTraderChat, // Use trader endpoint
      );
      setState(() {
        _messages = _chatService.getMessagesForChat(_currentChatId!);
      });
      // Web parity: fetching messages already marks as read server-side.
      
      // Only join socket room after successfully loading messages (confirms chat exists)
      // This matches web version behavior - join after chat is confirmed to exist
      if (mounted && _currentChatId != null && _currentChatId!.trim().isNotEmpty) {
        _tryJoinRoom();
      }
      
      // Scroll to bottom
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });
      
    } catch (e) {
      debugPrint('Error loading messages: $e');
      if (mounted) {
        final loc = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${loc.failedToLoadMessages}: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _sendMessage() async {
    final messageText = _messageController.text.trim();
    if (messageText.isEmpty || _currentChatId == null || _isSending) return;

    setState(() => _isSending = true);
    _messageController.clear();

    try {
      await _chatService.sendMessage(
        chatId: _currentChatId!,
        content: messageText,
        messageType: 'text',
        metadata: widget.adId != null ? {
          'ad_id': widget.adId,
          'ad_title': widget.adTitle,
        } : null,
      );

      setState(() {
        _messages = _chatService.getMessagesForChat(_currentChatId!);
      });

      // Scroll to bottom after sending
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToBottom();
      });

    } catch (e) {
      if (mounted) {
        final loc = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${loc.failedToSendMessage}: $e')),
        );
      }
      // Restore message text on error
      _messageController.text = messageText;
    } finally {
      setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    final currentUser = _authService.currentUser;
    
    if (_currentChatId == null || _currentChatId!.trim().isEmpty) {
      return Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
          elevation: 3,
          title: Text(
            loc.chat,
            style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w600),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              loc.chatNotAvailable,
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.textTheme.bodyLarge?.color),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 3,
        automaticallyImplyLeading: false,
        toolbarHeight: widget.adTitle != null ? 130 : 110,
        title: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
                  onPressed: () => Navigator.pop(context),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.colorScheme.primary, width: 2),
                  ),
                  child: ClipOval(
                    child: Container(
                      color: theme.colorScheme.primary,
                      child: Icon(
                        Icons.person,
                        color: theme.colorScheme.onPrimary,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(right: 8),
                  child: Icon(
                    Icons.info,
                    color: theme.colorScheme.primary,
                    size: 20,
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Center(
              child: Text(
                widget.otherPartyName ?? loc.chat,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (widget.adTitle != null) ...[
              SizedBox(height: 4),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${loc.aboutLabel}: ${widget.adTitle}',
                  style: TextStyle(
                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.9),
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: theme.colorScheme.primary))
          : Column(
              children: [
                Expanded(
                  child: _messages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: theme.iconTheme.color?.withOpacity(0.5),
                              ),
                              SizedBox(height: 16),
                              Text(
                                loc.startConversation,
                                style: TextStyle(
                                  color: theme.textTheme.bodyLarge?.color,
                                  fontSize: 16,
                                ),
                              ),
                              if (widget.adTitle != null) ...[
                                SizedBox(height: 8),
                                Text(
                                  loc.askAbout.replaceAll('{title}', widget.adTitle!),
                                  style: TextStyle(
                                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                                    fontSize: 14,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: EdgeInsets.all(16),
                          itemCount: _messages.length,
                          itemBuilder: (context, index) {
                            final message = _messages[index];
                            final isMyMessage = message.senderId == currentUser?.id;
                            return Padding(
                              padding: EdgeInsets.only(bottom: 16),
                              child: _buildMessage(theme, loc, message, isMyMessage),
                            );
                          },
                        ),
                ),
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    boxShadow: [
                      BoxShadow(
                        color: (theme.brightness == Brightness.dark ? Colors.black : Colors.black).withOpacity(0.1),
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: theme.colorScheme.primary, width: 1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _messageController,
                                  style: TextStyle(color: theme.textTheme.bodyLarge?.color),
                                  decoration: InputDecoration(
                                    hintText: widget.adTitle != null
                                        ? loc.askAbout.replaceAll('{title}', widget.adTitle!)
                                        : loc.typeMessage,
                                    hintStyle: TextStyle(
                                      color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                                      fontSize: 14,
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  onSubmitted: (_) => _sendMessage(),
                                  maxLines: null,
                                ),
                              ),
                              Container(
                                margin: EdgeInsets.only(right: 4),
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.attach_file,
                                  color: theme.colorScheme.primary,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      GestureDetector(
                        onTap: _isSending ? null : _sendMessage,
                        child: Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _isSending ? theme.colorScheme.surfaceContainerHighest : theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _isSending
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                )
                              : Icon(
                                  Icons.send,
                                  color: theme.colorScheme.onPrimary,
                                  size: 20,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildMessage(ThemeData theme, AppLocalizations loc, Message message, bool isMyMessage) {
    return Align(
      alignment: isMyMessage ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isMyMessage ? theme.colorScheme.primary : theme.cardColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: isMyMessage ? Radius.circular(20) : Radius.circular(4),
            bottomRight: isMyMessage ? Radius.circular(4) : Radius.circular(20),
          ),
          boxShadow: [
            BoxShadow(
              color: (theme.brightness == Brightness.dark ? Colors.black : Colors.black).withOpacity(0.1),
              blurRadius: 5,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.content,
              style: TextStyle(
                color: isMyMessage ? theme.colorScheme.onPrimary : theme.textTheme.bodyLarge?.color,
                fontSize: 15,
              ),
            ),
            SizedBox(height: 4),
            Text(
              _formatTime(message.timestamp, loc),
              style: TextStyle(
                color: isMyMessage
                    ? theme.colorScheme.onPrimary.withOpacity(0.8)
                    : theme.textTheme.bodySmall?.color?.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime, AppLocalizations loc) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);
    
    if (messageDate == today) {
      return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } else if (messageDate == today.subtract(Duration(days: 1))) {
      return loc.yesterday;
    } else {
      return '${dateTime.day}/${dateTime.month}';
    }
  }
}