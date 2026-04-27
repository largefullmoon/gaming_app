import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/chat_service.dart';
import '../../services/socket_service.dart';
import '../../models/app_models.dart';
import '../../l10n/app_localizations.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  _ChatListScreenState createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  late ChatService _chatService;
  late SocketService _socketService;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chatService = Provider.of<ChatService>(context, listen: false);
    _socketService = Provider.of<SocketService>(context, listen: false);
    _ensureSocketConnected();
    _loadChats();
  }

  Future<void> _ensureSocketConnected() async {
    if (!_socketService.isConnected) {
      debugPrint('ChatListScreen: Socket not connected, connecting...');
      _socketService.connect();
    }
  }

  Future<void> _loadChats() async {
    try {
      setState(() => _isLoading = true);
      await _chatService.getChats();
    } catch (e) {
      if (mounted) {
        final loc = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${loc.failedToLoadChats}: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.cardColor,
        elevation: 3,
        title: Text(
          loc.messages,
          style: TextStyle(
            color: theme.colorScheme.primary,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: theme.colorScheme.primary))
          : Consumer<ChatService>(
              builder: (context, chatService, child) {
                if (chatService.chats.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 80,
                          color: theme.iconTheme.color?.withOpacity(0.5),
                        ),
                        SizedBox(height: 16),
                        Text(
                          loc.noConversationsYet,
                          style: TextStyle(
                            fontSize: 18,
                            color: theme.textTheme.bodyLarge?.color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          loc.startChattingWithSellers,
                          style: TextStyle(
                            fontSize: 14,
                            color: theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _loadChats,
                  color: theme.colorScheme.primary,
                  child: ListView.builder(
                    itemCount: chatService.chats.length,
                    itemBuilder: (context, index) {
                      final chat = chatService.chats[index];
                      return _buildChatItem(theme, loc, chat);
                    },
                  ),
                );
              },
            ),
    );
  }

  Widget _buildChatItem(ThemeData theme, AppLocalizations loc, Chat chat) {
    final hasUnread = chat.unreadCount > 0;
    
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: (theme.brightness == Brightness.dark ? Colors.black : Colors.black).withOpacity(0.05),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatScreen(
                chatId: chat.id,
                otherPartyName: chat.otherPartyName,
                otherPartyId: chat.otherPartyId,
              ),
            ),
          );
        },
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: hasUnread ? theme.colorScheme.primary : (theme.dividerColor),
              width: 2,
            ),
          ),
          child: ClipOval(
            child: Container(
              color: hasUnread ? theme.colorScheme.primary : theme.colorScheme.surfaceContainerHighest,
              child: Icon(
                Icons.person,
                color: hasUnread ? theme.colorScheme.onPrimary : (theme.iconTheme.color ?? theme.textTheme.bodyMedium?.color),
                size: 28,
              ),
            ),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                chat.otherPartyName.isNotEmpty ? chat.otherPartyName : loc.unknownUser,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: hasUnread ? FontWeight.bold : FontWeight.w500,
                  color: theme.textTheme.bodyLarge?.color,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasUnread)
              Container(
                padding: EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  chat.unreadCount.toString(),
                  style: TextStyle(
                    color: theme.colorScheme.onPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chat.lastMessage != null && chat.lastMessage!.isNotEmpty)
              Text(
                chat.lastMessage!,
                style: TextStyle(
                  fontSize: 14,
                  color: hasUnread ? theme.textTheme.bodyLarge?.color : theme.textTheme.bodyMedium?.color?.withOpacity(0.8),
                  fontWeight: hasUnread ? FontWeight.w500 : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            else
              Text(
                loc.noMessages,
                style: TextStyle(
                  fontSize: 14,
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.8),
                  fontStyle: FontStyle.italic,
                ),
              ),
            SizedBox(height: 4),
            if (chat.lastMessageTime != null)
              Text(
                _formatTime(chat.lastMessageTime!, loc),
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color?.withOpacity(0.8),
                ),
              ),
          ],
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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