import 'dart:async';
import 'dart:convert';
import '../models/peer_chat.dart';

class ChatService {
  static final ChatService _instance = ChatService._internal();
  factory ChatService() => _instance;
  ChatService._internal();

  // Current logged in user profile (can be customized)
  final PeerUser currentUser = PeerUser(
    id: 'user_me',
    name: 'You (Sai)',
    username: 'saiteja',
    avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150',
    isOnline: true,
  );

  // Active peer contacts
  final List<PeerUser> contacts = [
    PeerUser(
      id: 'user_rahul',
      name: 'Rahul Sharma',
      username: 'rahul_btech',
      avatarUrl: 'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?auto=format&fit=crop&w=150',
      isOnline: true,
      lastSeen: 'Online',
    ),
    PeerUser(
      id: 'user_sneha',
      name: 'Sneha Reddy',
      username: 'sneha_r',
      avatarUrl: 'https://images.unsplash.com/photo-1494790108377-be9c29b29330?auto=format&fit=crop&w=150',
      isOnline: true,
      lastSeen: 'Online',
    ),
    PeerUser(
      id: 'user_aditya',
      name: 'Aditya Varma',
      username: 'aditya_v',
      avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=150',
      isOnline: false,
      lastSeen: 'Today at 5:20 PM',
    ),
  ];

  final Map<String, List<PeerMessage>> _conversationMessages = {};
  final StreamController<Map<String, List<PeerMessage>>> _chatStream =
      StreamController<Map<String, List<PeerMessage>>>.broadcast();

  Stream<Map<String, List<PeerMessage>>> get chatUpdates => _chatStream.stream;

  void initDemoChats() {
    if (_conversationMessages.isNotEmpty) return;

    final now = DateTime.now();

    // Conversation with Rahul
    _conversationMessages['conv_rahul'] = [
      PeerMessage(
        id: 'm1',
        conversationId: 'conv_rahul',
        senderId: 'user_rahul',
        senderName: 'Rahul Sharma',
        text: 'Bro, did you practice today’s speaking alarm topic?',
        timestamp: now.subtract(const Duration(minutes: 45)),
      ),
      PeerMessage(
        id: 'm2',
        conversationId: 'conv_rahul',
        senderId: 'user_me',
        senderName: 'You',
        text: 'Yes! The AI gave feedback in Telugu and English. Really helpful.',
        timestamp: now.subtract(const Duration(minutes: 40)),
      ),
      PeerMessage(
        id: 'm3',
        conversationId: 'conv_rahul',
        senderId: 'user_rahul',
        senderName: 'Rahul Sharma',
        text: 'Awesome, send me the aptitude PDF if you found good resources!',
        timestamp: now.subtract(const Duration(minutes: 20)),
      ),
    ];

    // Conversation with Sneha
    _conversationMessages['conv_sneha'] = [
      PeerMessage(
        id: 'm4',
        conversationId: 'conv_sneha',
        senderId: 'user_sneha',
        senderName: 'Sneha Reddy',
        text: 'Hey! Any updates on software internships for 2028 batch?',
        timestamp: now.subtract(const Duration(hours: 2)),
      ),
      PeerMessage(
        id: 'm5',
        conversationId: 'conv_sneha',
        senderId: 'user_me',
        senderName: 'You',
        text: 'Akshu is auto-tracking them. I will share the shortlist soon.',
        timestamp: now.subtract(const Duration(hours: 1)),
      ),
    ];

    _chatStream.add(_conversationMessages);
  }

  List<PeerMessage> getMessages(String conversationId) {
    return _conversationMessages[conversationId] ?? [];
  }

  Future<void> sendMessage({
    required String conversationId,
    required String text,
    MediaType mediaType = MediaType.text,
    String? mediaUrl,
  }) async {
    final list = _conversationMessages.putIfAbsent(conversationId, () => []);

    // End-to-end encryption simulation tag
    final encryptedText = _encryptPayload(text);

    final msg = PeerMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      conversationId: conversationId,
      senderId: currentUser.id,
      senderName: currentUser.name,
      text: _decryptPayload(encryptedText), // Decrypted for local UI rendering
      mediaType: mediaType,
      mediaUrl: mediaUrl,
      timestamp: DateTime.now(),
      isEncrypted: true,
      isRead: false,
    );

    list.add(msg);
    _chatStream.add(_conversationMessages);

    // Auto simulated response from peer after 2 seconds for interactive feel
    Timer(const Duration(seconds: 2), () {
      _simulatePeerResponse(conversationId);
    });
  }

  void _simulatePeerResponse(String conversationId) {
    final list = _conversationMessages[conversationId];
    if (list == null) return;

    final lastUserMsg = list.last.text.toLowerCase();
    String reply = "Got it! Thanks for sharing.";
    String peerName = "Friend";

    if (conversationId == 'conv_rahul') {
      peerName = "Rahul Sharma";
      if (lastUserMsg.contains('pdf') || lastUserMsg.contains('aptitude')) {
        reply = "Thanks man, checking out the aptitude problems now!";
      } else {
        reply = "Nice! Let's sync up after college lab today.";
      }
    } else if (conversationId == 'conv_sneha') {
      peerName = "Sneha Reddy";
      reply = "Super, let me know when the applications open!";
    }

    final peerMsg = PeerMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      conversationId: conversationId,
      senderId: 'peer',
      senderName: peerName,
      text: reply,
      timestamp: DateTime.now(),
      isEncrypted: true,
      isRead: true,
    );

    list.add(peerMsg);
    _chatStream.add(_conversationMessages);
  }

  // Client-side AES/Cipher simulation for E2EE guarantees
  String _encryptPayload(String plainText) {
    final bytes = utf8.encode(plainText);
    return base64.encode(bytes);
  }

  String _decryptPayload(String cipherText) {
    final bytes = base64.decode(cipherText);
    return utf8.decode(bytes);
  }
}

