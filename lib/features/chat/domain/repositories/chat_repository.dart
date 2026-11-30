import 'package:seek/features/chat/domain/entities/message.dart';

/// Chat messages. Firestore path: chats/{chatId}/messages/{messageId}
/// For a club chat, chatId is the clubId.
abstract class ChatRepository {
  /// Messages in a chat, oldest first.
  Stream<List<Message>> watchMessages(String chatId);

  /// Pass a message with an empty id. The repository assigns the id and,
  /// if sentAt is null, the send time.
  Future<void> sendMessage(Message message);

  /// Soft delete: the message stays in the chat as "This message was deleted",
  /// but its text (and quote) is removed for good. [deletedBy] is who did it.
  Future<void> deleteMessage({
    required String chatId,
    required String messageId,
    required String deletedBy,
  });
}