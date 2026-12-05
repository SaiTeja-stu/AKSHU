import '../theme/akshu_theme.dart';
import 'package:flutter/material.dart';
import '../services/chat_service.dart';
import '../models/peer_chat.dart';
import 'chat_conversation_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({super.key});

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  final ChatService _chatService = ChatService();


  @override
  void initState() {
    super.initState();
    _chatService.initDemoChats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AkshuColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Encrypted Chats",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
            color: AkshuColors.textPrimary,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.qr_code_scanner, color: AkshuColors.secondary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Scan QR to add a new friend to Akshu!")),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1E2E),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF282C40)),
              ),
              child: TextField(
                style: TextStyle(color: AkshuColors.textPrimary),
                decoration: InputDecoration(
                  icon: Icon(Icons.search, color: AkshuColors.textMuted),
                  hintText: "Search chats or username...",
                  hintStyle: TextStyle(color: AkshuColors.textMuted, fontSize: 14),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),

          // Active Friends Stories Row (Instagram style)
          SizedBox(
            height: 95,
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _chatService.contacts.length,
              itemBuilder: (context, index) {
                final contact = _chatService.contacts[index];
                return Padding(
                  padding: EdgeInsets.only(right: 16.0),
                  child: Column(
                    children: [
                      Stack(
                        children: [
                          Container(
                            padding: EdgeInsets.all(2.5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: contact.isOnline
                                  ? const LinearGradient(
                                      colors: [AkshuColors.secondary, AkshuColors.primary],
                                    )
                                  : null,
                              border: contact.isOnline
                                  ? null
                                  : Border.all(color: AkshuColors.border, width: 2),
                            ),
                            child: CircleAvatar(
                              radius: 26,
                              backgroundColor: const Color(0xFF2E1C4D),
                              child: Text(
                                contact.name.substring(0, 1),
                                style: TextStyle(
                                  color: AkshuColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ),
                          if (contact.isOnline)
                            Positioned(
                              bottom: 2,
                              right: 2,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: AkshuColors.secondary,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AkshuColors.bg, width: 2),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        contact.name.split(' ').first,
                        style: TextStyle(color: AkshuColors.textSecondary, fontSize: 12),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          Divider(color: AkshuColors.border, height: 1),

          // Conversations List
          Expanded(
            child: StreamBuilder<Map<String, List<PeerMessage>>>(
              stream: _chatService.chatUpdates,
              initialData: {
                'conv_rahul': _chatService.getMessages('conv_rahul'),
                'conv_sneha': _chatService.getMessages('conv_sneha'),
              },
              builder: (context, snapshot) {
                final rahulMsgs = snapshot.data?['conv_rahul'] ?? [];
                final snehaMsgs = snapshot.data?['conv_sneha'] ?? [];

                final chats = [
                  {
                    'id': 'conv_rahul',
                    'user': _chatService.contacts[0],
                    'lastMsg': rahulMsgs.isNotEmpty ? rahulMsgs.last.text : 'Start chatting',
                    'time': 'Just now',
                    'unread': 0,
                  },
                  {
                    'id': 'conv_sneha',
                    'user': _chatService.contacts[1],
                    'lastMsg': snehaMsgs.isNotEmpty ? snehaMsgs.last.text : 'Start chatting',
                    'time': '1h ago',
                    'unread': 1,
                  },
                ];

                return ListView.builder(
                  itemCount: chats.length,
                  itemBuilder: (context, index) {
                    final item = chats[index];
                    final PeerUser user = item['user'] as PeerUser;
                    final lastMsg = item['lastMsg'] as String;
                    final time = item['time'] as String;
                    final unread = item['unread'] as int;

                    return ListTile(
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      leading: Stack(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AkshuColors.primary,
                            child: Text(
                              user.name.substring(0, 1),
                              style: TextStyle(
                                color: AkshuColors.textPrimary,
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          if (user.isOnline)
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: AkshuColors.secondary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AkshuColors.bg,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                      title: Text(
                        user.name,
                        style: TextStyle(
                          color: AkshuColors.textPrimary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Row(
                        children: [
                          Icon(Icons.lock, size: 12, color: AkshuColors.secondary),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              lastMsg,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: unread > 0 ? Colors.white : AkshuColors.textMuted,
                                fontWeight: unread > 0 ? FontWeight.bold : FontWeight.normal,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            time,
                            style: TextStyle(color: AkshuColors.textMuted, fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          if (unread > 0)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              decoration: BoxDecoration(
                                color: AkshuColors.primary,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                unread.toString(),
                                style: TextStyle(
                                  color: AkshuColors.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatConversationScreen(
                              conversationId: item['id'] as String,
                              recipient: user,
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AkshuColors.primary,
        child: Icon(Icons.chat, color: AkshuColors.textPrimary),
        onPressed: () {
          _showStartNewChatDialog(context);
        },
      ),
    );
  }

  void _showStartNewChatDialog(BuildContext context) {
    final textController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1B1E2E),
        title: Text("New Encrypted Chat", style: TextStyle(color: AkshuColors.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Enter your classmate's username or phone number who installed Akshu:",
              style: TextStyle(color: AkshuColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: textController,
              style: TextStyle(color: AkshuColors.textPrimary),
              decoration: InputDecoration(
                hintText: "e.g. aditya_cse",
                hintStyle: TextStyle(color: AkshuColors.textMuted),
                filled: true,
                fillColor: Color(0xFF161928),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: Text("Cancel", style: TextStyle(color: AkshuColors.textMuted)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AkshuColors.primary),
            child: Text("Start Chat", style: TextStyle(color: AkshuColors.textPrimary)),
            onPressed: () {
              Navigator.pop(context);
              if (textController.text.isNotEmpty) {
                final newUser = PeerUser(
                  id: 'user_${textController.text}',
                  name: textController.text,
                  username: textController.text,
                  avatarUrl: '',
                  isOnline: true,
                );
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChatConversationScreen(
                      conversationId: 'conv_${textController.text}',
                      recipient: newUser,
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
