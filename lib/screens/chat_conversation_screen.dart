import '../theme/akshu_theme.dart';
import 'package:flutter/material.dart';
import '../models/peer_chat.dart';
import '../services/chat_service.dart';
import '../services/system_service.dart';

class ChatConversationScreen extends StatefulWidget {
  final String conversationId;
  final PeerUser recipient;

  const ChatConversationScreen({
    super.key,
    required this.conversationId,
    required this.recipient,
  });

  @override
  State<ChatConversationScreen> createState() => _ChatConversationScreenState();
}

class _ChatConversationScreenState extends State<ChatConversationScreen> {
  final ChatService _chatService = ChatService();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _chatService.sendMessage(
      conversationId: widget.conversationId,
      text: text,
    );
    _controller.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendAttachment(String type) {
    _chatService.sendMessage(
      conversationId: widget.conversationId,
      text: "📎 Shared an $type",
      mediaType: type == 'Image' ? MediaType.image : MediaType.file,
    );
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AkshuColors.bg,
      appBar: AppBar(
        backgroundColor: const Color(0xFF161928),
        elevation: 0,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AkshuColors.primary,
              child: Text(
                widget.recipient.name.substring(0, 1),
                style: TextStyle(color: AkshuColors.textPrimary, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.recipient.name,
                    style: TextStyle(
                      color: AkshuColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: widget.recipient.isOnline
                              ? AkshuColors.secondary
                              : AkshuColors.textMuted,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        widget.recipient.isOnline ? "Online" : widget.recipient.lastSeen,
                        style: TextStyle(color: AkshuColors.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.call_outlined, color: AkshuColors.textSecondary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Voice call feature coming in Phase 3!")),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.videocam_outlined, color: AkshuColors.textSecondary),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Encrypted video call coming in Phase 3!")),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // E2EE Security Banner
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF1B1E2E),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF282C40)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock, color: AkshuColors.secondary, size: 14),
                SizedBox(width: 8),
                Text(
                  "Messages are end-to-end encrypted with Akshu Guard.",
                  style: TextStyle(color: AkshuColors.textMuted, fontSize: 11),
                ),
              ],
            ),
          ),

          // Messages List
          Expanded(
            child: StreamBuilder<Map<String, List<PeerMessage>>>(
              stream: _chatService.chatUpdates,
              initialData: {
                widget.conversationId: _chatService.getMessages(widget.conversationId),
              },
              builder: (context, snapshot) {
                final messages = snapshot.data?[widget.conversationId] ?? [];
                return ListView.builder(
                  controller: _scrollController,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    final isMe = msg.senderId == _chatService.currentUser.id;

                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: EdgeInsets.only(bottom: 10),
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.of(context).size.width * 0.75,
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: isMe
                              ? const LinearGradient(
                                  colors: [AkshuColors.primary, Color(0xFF5B4BC4)],
                                )
                              : null,
                          color: isMe ? null : const Color(0xFF1E2337),
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(16),
                            topRight: const Radius.circular(16),
                            bottomLeft: Radius.circular(isMe ? 16 : 4),
                            bottomRight: Radius.circular(isMe ? 4 : 16),
                          ),
                          border: isMe ? null : Border.all(color: const Color(0xFF282C40)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              msg.text,
                              style: TextStyle(
                                color: AkshuColors.textPrimary,
                                fontSize: 15,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  "${msg.timestamp.hour.toString().padLeft(2, '0')}:${msg.timestamp.minute.toString().padLeft(2, '0')}",
                                  style: TextStyle(color: AkshuColors.textMuted, fontSize: 10),
                                ),
                                if (isMe) ...[
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.done_all,
                                    size: 14,
                                    color: AkshuColors.secondary, // Double blue ticks!
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Bottom Input Bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: const Color(0xFF161928),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.add_circle_outline, color: AkshuColors.secondary),
                    onPressed: () {
                      _showAttachmentSheet(context);
                    },
                  ),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1F2438),
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: TextField(
                        controller: _controller,
                        style: TextStyle(color: AkshuColors.textPrimary),
                        decoration: InputDecoration(
                          hintText: "Message...",
                          hintStyle: TextStyle(color: AkshuColors.textMuted, fontSize: 14),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _send,
                    child: Container(
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AkshuColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.send, color: AkshuColors.textPrimary, size: 18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAttachmentSheet(BuildContext context) {
    showModalBottomSheet(
      backgroundColor: const Color(0xFF1B1E2E),
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.spaceAround,
          children: [
            _buildOption(Icons.calendar_month, "Schedule", () {
              Navigator.pop(context);
              _chatService.sendMessage(
                conversationId: widget.conversationId,
                text: "📅 Shared Study Schedule:\n• 09:00 AM - Data Structures\n• 02:00 PM - 2028 Placement Coding Lab\n• 05:30 PM - Quantitative Aptitude\n• 09:00 PM - Impromptu Speaking Challenge",
              );
              _scrollToBottom();
            }),
            _buildOption(Icons.currency_rupee, "Pay UPI", () {
              Navigator.pop(context);
              SystemService.openUpiPayment(amount: 100);
              _chatService.sendMessage(
                conversationId: widget.conversationId,
                text: "💸 Sent ₹100 payment intent via UPI. Confirm in payment app!",
              );
              _scrollToBottom();
            }),
            _buildOption(Icons.image, "Gallery", () {
              Navigator.pop(context);
              _sendAttachment("Image");
            }),
            _buildOption(Icons.camera_alt, "Camera", () {
              Navigator.pop(context);
              _sendAttachment("Photo");
            }),
            _buildOption(Icons.mic, "Voice Note", () {
              Navigator.pop(context);
              _sendAttachment("Voice Note");
            }),
            _buildOption(Icons.description, "Document", () {
              Navigator.pop(context);
              _sendAttachment("Aptitude PDF");
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: const Color(0xFF28254A),
            child: Icon(icon, color: AkshuColors.secondary, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: AkshuColors.textSecondary, fontSize: 12)),
        ],
      ),
    );
  }
}

