enum MessageType { text, system }

class ChatMessage {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final MessageType type;
  final DateTime sentAt;
  final bool isRead;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.type = MessageType.text,
    required this.sentAt,
    this.isRead = false,
  });

  ChatMessage copyWith({bool? isRead}) => ChatMessage(
        id: id,
        senderId: senderId,
        senderName: senderName,
        text: text,
        type: type,
        sentAt: sentAt,
        isRead: isRead ?? this.isRead,
      );
}

class MockChatData {
  static List<ChatMessage> tripChat(
      String driverName, String passengerId) {
    final now = DateTime.now();
    return [
      ChatMessage(
        id: 'msg0',
        senderId: 'system',
        senderName: 'System',
        text: 'Chat started. Your driver $driverName is on the way.',
        type: MessageType.system,
        sentAt: now.subtract(const Duration(minutes: 5)),
        isRead: true,
      ),
      ChatMessage(
        id: 'msg1',
        senderId: 'driver',
        senderName: driverName,
        text: 'Hello! I am on my way to your pickup location.',
        sentAt: now.subtract(const Duration(minutes: 4)),
        isRead: true,
      ),
      ChatMessage(
        id: 'msg2',
        senderId: passengerId,
        senderName: 'You',
        text: 'Great! I will be waiting outside.',
        sentAt: now.subtract(const Duration(minutes: 3)),
        isRead: true,
      ),
      ChatMessage(
        id: 'msg3',
        senderId: 'driver',
        senderName: driverName,
        text: 'I am arriving in 2 minutes. Look for a white Toyota.',
        sentAt: now.subtract(const Duration(minutes: 1)),
        isRead: true,
      ),
    ];
  }
}

// ── Quick replies ─────────────────────────────────────────
const kQuickReplies = [
  "I'm on my way",
  'Almost there!',
  'Please wait 2 min',
  "I've arrived",
  "Can't find you",
];
