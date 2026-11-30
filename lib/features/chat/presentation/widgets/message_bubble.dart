import 'package:flutter/material.dart';
import 'package:seek/features/chat/domain/entities/message.dart';
import 'package:seek/features/chat/presentation/widgets/quoted_message.dart';

/// One chat message. My messages are on the right, others on the left.
/// System messages (isSystem) are shown as small centered text.
/// A reply shows the quoted message on top. Swipe right = reply, long press = menu.
/// A deleted message is shown as a small note: "This message was deleted".
class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMine;
  final bool showSenderName;
  final VoidCallback? onReply;
  final VoidCallback? onLongPress;

  /// True when this is a reply and the message it answers was deleted since.
  final bool quoteDeleted;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    this.showSenderName = true,
    this.onReply,
    this.onLongPress,
    this.quoteDeleted = false,
  });

  /// "You deleted this message" / "This message was deleted", or the admin text.
  String get _deletedLabel {
    final byAuthor =
        message.deletedBy == null || message.deletedBy == message.senderId;
    if (!byAuthor) return 'This message was removed by an admin';
    return isMine ? 'You deleted this message' : 'This message was deleted';
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final local = time.toLocal();
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (message.isSystem) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: Text(
            message.text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
          ),
        ),
      );
    }

    if (message.isDeleted) {
      return Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.block, size: 16, color: theme.hintColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  _deletedLabel,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.hintColor,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final textColor = isMine ? colors.onPrimary : colors.onSurface;
    final time = _formatTime(message.sentAt);

    return GestureDetector(
      onLongPress: onLongPress,
      // A quick swipe to the right starts a reply.
      onHorizontalDragEnd: onReply == null
          ? null
          : (details) {
              if ((details.primaryVelocity ?? 0) > 300) onReply!();
            },
      child: Align(
        alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75,
          ),
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isMine ? colors.primary : colors.surface,
              border: isMine ? null : Border.all(color: colors.outlineVariant),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isMine ? 16 : 4),
                bottomRight: Radius.circular(isMine ? 4 : 16),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (showSenderName && !isMine)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      message.senderName,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                if (message.isReply)
                  QuotedMessage(
                    senderName: message.replyToSenderName ?? 'Someone',
                    text: message.replyToText ?? '',
                    onColoredBubble: isMine,
                    isDeleted: quoteDeleted,
                  ),
                Text(
                  message.text,
                  style: theme.textTheme.bodyMedium?.copyWith(color: textColor),
                ),
                if (time.isNotEmpty)
                  Align(
                    alignment: Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        time,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isMine ? colors.onPrimary : theme.hintColor,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}