import 'package:flutter/material.dart';

/// The small quote at the top of a reply: who wrote the message and what it said.
/// [onColoredBubble] is true inside my own (colored) bubble.
/// [isDeleted]: the quoted message was deleted since, so its text is not shown.
class QuotedMessage extends StatelessWidget {
  final String senderName;
  final String text;
  final bool onColoredBubble;
  final bool isDeleted;

  const QuotedMessage({
    super.key,
    required this.senderName,
    required this.text,
    this.onColoredBubble = false,
    this.isDeleted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = onColoredBubble ? colors.onPrimary : colors.primary;
    final textColor = onColoredBubble ? colors.onPrimary : colors.onSurface;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 3, color: accent),
              Expanded(
                child: Container(
                  color: accent.withValues(alpha: 0.12),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        senderName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        isDeleted ? 'This message was deleted' : text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: textColor,
                          fontStyle: isDeleted ? FontStyle.italic : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}