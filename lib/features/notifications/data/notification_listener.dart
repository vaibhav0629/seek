import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:seek/app/router/app_router.dart';
import 'package:seek/app/router/app_routes.dart';
import 'package:seek/features/auth/data/auth_providers.dart';
import 'package:seek/features/notifications/data/local_notification_service.dart';
import 'package:seek/features/notifications/data/notification_providers.dart';
import 'package:seek/features/notifications/domain/entities/app_notification.dart';

/// Watches unread notifications for the signed-in user and shows a local
/// banner whenever a new one arrives.
final notificationListenerProvider = Provider<void>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return;

  final service = LocalNotificationService.instance;
  service.onTap = (route) => ref.read(routerProvider).push(route);
  service.init();

  var initialized = false;
  final seenIds = <String>{};

  ref.listen<AsyncValue<List<AppNotification>>>(
    unreadNotificationsProvider,
    (previous, next) {
      final list = next.value;
      if (list == null) return;

      // Skip existing unread notifications on first load so we don't spam.
      if (!initialized) {
        initialized = true;
        seenIds.addAll(list.map((n) => n.id));
        return;
      }

      for (final n in list) {
        if (!seenIds.add(n.id)) continue;

        final openChat = activeChatId.value;
        final isViewingThisChat = n.type == 'chat' &&
            openChat != null &&
            n.route == AppRoutes.clubChat(openChat);

        if (isViewingThisChat) {
          ref.read(notificationRepositoryProvider).markRead(n.id);
          continue;
        }

        service.show(
          id: n.id.hashCode,
          title: n.title,
          body: n.body,
          payload: n.route,
        );
      }
    },
  );
});