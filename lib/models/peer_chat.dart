class PeerUser {
  final String id;
  final String name;
  final String username;
  final String avatarUrl;
  final bool isOnline;
  final String lastSeen;

  PeerUser({
    required this.id,
    required this.name,
    required this.username,
    required this.avatarUrl,
    this.isOnline = false,
    this.lastSeen = 'Recently',
  });
}

enum MediaType { text, image, audio, file }

class PeerMessage {
  final String id;
  final String conversationId;
  final String senderId;
  final String senderName;
  final String text;
  final String? mediaUrl;
  final MediaType mediaType;
  final DateTime timestamp;
  final bool isEncrypted;
  final bool isRead;

  PeerMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.mediaUrl,
    this.mediaType = MediaType.text,
    required this.timestamp,
    this.isEncrypted = true,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'mediaUrl': mediaUrl,
      'mediaType': mediaType.name,
      'timestamp': timestamp.toIso8601String(),
      'isEncrypted': isEncrypted ? 1 : 0,
      'isRead': isRead ? 1 : 0,
    };
  }

  factory PeerMessage.fromMap(Map<String, dynamic> map) {
    return PeerMessage(
      id: map['id'],
      conversationId: map['conversationId'],
      senderId: map['senderId'],
      senderName: map['senderName'],
      text: map['text'],
      mediaUrl: map['mediaUrl'],
      mediaType: MediaType.values.firstWhere(
        (e) => e.name == map['mediaType'],
        orElse: () => MediaType.text,
      ),
      timestamp: DateTime.parse(map['timestamp']),
      isEncrypted: map['isEncrypted'] == 1,
      isRead: map['isRead'] == 1,
    );
  }
}

class PeerConversation {
  final String id;
  final PeerUser user;
  final PeerMessage lastMessage;
  final int unreadCount;

  PeerConversation({
    required this.id,
    required this.user,
    required this.lastMessage,
    this.unreadCount = 0,
  });
}

