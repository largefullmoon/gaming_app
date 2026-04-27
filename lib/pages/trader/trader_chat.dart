import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/chat_service.dart';
import '../../services/socket_service.dart';
import '../../l10n/app_localizations.dart';
import '../../pages/user/chat_screen.dart';

class TraderChat extends StatefulWidget {
  const TraderChat({Key? key}) : super(key: key);

  @override
  State<TraderChat> createState() => _TraderChatState();
}

class _TraderChatState extends State<TraderChat> {
  @override
  void initState() {
    super.initState();
    _ensureSocketConnected();
    _loadChats();
  }

  Future<void> _ensureSocketConnected() async {
    final socketService = Provider.of<SocketService>(context, listen: false);
    if (!socketService.isConnected) {
      debugPrint('TraderChat: Socket not connected, connecting...');
      socketService.connect();
    }
  }

  Future<void> _loadChats() async {
    // Load trader chats
    final chatService = Provider.of<ChatService>(context, listen: false);
    await chatService.getTraderChats();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;
    return Consumer<ChatService>(
      builder: (context, chatService, child) {
        final chats = chatService.chats;

        if (chatService.isLoading) {
          return Center(child: CircularProgressIndicator(color: theme.colorScheme.primary));
        }

        if (chats.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.message, size: 64, color: theme.iconTheme.color),
                SizedBox(height: 16),
                Text(
                  loc.noCustomerMessagesYet,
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
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chat = chats[index];
            return Card(
              margin: EdgeInsets.only(bottom: 12),
              color: theme.cardColor,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
                  child: Text(
                    chat.otherPartyName.isNotEmpty 
                        ? chat.otherPartyName[0].toUpperCase() 
                        : '?',
                    style: TextStyle(color: theme.colorScheme.primary),
                  ),
                ),
                title: Text(
                  chat.otherPartyName,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  chat.lastMessage ?? loc.noMessagesYet,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
                trailing: chat.unreadCount > 0
                    ? Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          chat.unreadCount > 99 ? '99+' : chat.unreadCount.toString(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : null,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(
                        chatId: chat.id,
                        otherPartyName: chat.otherPartyName,
                        otherPartyId: chat.otherPartyId,
                        chatType: 'trader', // Mark as trader chat
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
