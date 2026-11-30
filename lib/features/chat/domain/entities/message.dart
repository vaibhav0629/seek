import 'package:seek/core/utils/firestore_parsing.dart';

class Message {
  final String id;
  final String chatId;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime? sentAt;
  final bool isSystem;

  // Filled when this message is a reply. They hold a copy of the message that
  // is answered, so the quote shows without looking anything up.
  final String? replyToId;
  final String? replyToSenderId;
  final String? replyToSenderName;
  final String? replyToText;

  const Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.senderName,
    required this.text,
    this.sentAt,
    this.isSystem = false,
    this.replyToId,
    this.replyToSenderId,
    this.replyToSenderName,
    this.replyToText,
  });

  bool get isReply => replyToId != null;

  /// A short one-line version of a text, used for the quote of a reply.
  static String snippetOf(String text, {int maxLength = 100}) {
    final oneLine = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (oneLine.length <= maxLength) return oneLine;
    return '${oneLine.substring(0, maxLength - 1).trimRight()}…';
  }

  factory Message.fromMap(Map<String, dynamic> map, String id) => Message(
        id: id,
        chatId: map['chatId'] as String? ?? '',
        senderId: map['senderId'] as String? ?? '',
        senderName: map['senderName'] as String? ?? '',
        text: map['text'] as String? ?? '',
        sentAt: dateFromFirestore(map['sentAt']),
        isSystem: map['isSystem'] as bool? ?? false,
        replyToId: map['replyToId'] as String?,
        replyToSenderId: map['replyToSenderId'] as String?,
        replyToSenderName: map['replyToSenderName'] as String?,
        replyToText: map['replyToText'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'chatId': chatId,
        'senderId': senderId,
        'senderName': senderName,
        'text': text,
        'sentAt': dateToFirestore(sentAt),
        'isSystem': isSystem,
        // Only written for replies, so normal messages stay as small as before.
        if (replyToId != null) 'replyToId': replyToId,
        if (replyToSenderId != null) 'replyToSenderId': replyToSenderId,
        if (replyToSenderName != null) 'replyToSenderName': replyToSenderName,
        if (replyToText != null) 'replyToText': replyToText,
      };

  /// The same message with another id or send time (everything else is kept).
  Message copyWith({String? id, DateTime? sentAt}) => Message(
        id: id ?? this.id,
        chatId: chatId,
        senderId: senderId,
        senderName: senderName,
        text: text,
        sentAt: sentAt ?? this.sentAt,
        isSystem: isSystem,
        replyToId: replyToId,
        replyToSenderId: replyToSenderId,
        replyToSenderName: replyToSenderName,
        replyToText: replyToText,
      );
}