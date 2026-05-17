import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_drive/features/chat/domain/entities/chat_entity.dart';

class ChatNotifier extends StateNotifier<List<ChatMessage>> {
  final String currentUserId;
  final String driverName;

  ChatNotifier({required this.currentUserId, required this.driverName})
      : super(MockChatData.tripChat(driverName, currentUserId));

  void sendMessage(String text) {
    if (text.trim().isEmpty) return;
    final msg = ChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      senderId: currentUserId,
      senderName: 'You',
      text: text.trim(),
      sentAt: DateTime.now(),
      isRead: false,
    );
    state = [...state, msg];

    // Mock: auto-reply from driver after 1.5s
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      final replies = ['OK, got it!', 'Sure!', 'On my way!', '👍'];
      final reply = ChatMessage(
        id: 'msg_r_${DateTime.now().millisecondsSinceEpoch}',
        senderId: 'driver',
        senderName: driverName,
        text: replies[DateTime.now().second % replies.length],
        sentAt: DateTime.now(),
        isRead: false,
      );
      state = [...state, reply];
    });
  }

  void markAllRead() {
    state = state.map((m) => m.copyWith(isRead: true)).toList();
  }
}

// Family-based provider so it can be scoped per trip
final chatProvider = StateNotifierProvider.family<ChatNotifier,
    List<ChatMessage>, ({String userId, String driverName})>(
  (ref, args) => ChatNotifier(
    currentUserId: args.userId,
    driverName: args.driverName,
  ),
);
