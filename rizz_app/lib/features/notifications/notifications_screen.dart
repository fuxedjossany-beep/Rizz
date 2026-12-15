import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_chip.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/activity.dart';
import '../../state/auth.dart';
import '../../state/providers.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _onlyUnread = false;

  void _open(AppNotification notification) {
    ref.read(notificationsProvider.notifier).markRead(notification.id);
    final route = notification.route;
    if (route != null) {
      // Seller and buyer areas live in different shells with different gates.
      // Switching mode first makes the deep link land where it belongs.
      final session = ref.read(authProvider).session;
      final isSellerRoute = route.startsWith('/seller');
      if (isSellerRoute) {
        if (session != null &&
            session.canSell &&
            session.activeMode != AppMode.vendedor) {
          ref.read(authProvider.notifier).switchMode(AppMode.vendedor);
        }
      } else if (session != null && session.activeMode != AppMode.comprador) {
        ref.read(authProvider.notifier).switchMode(AppMode.comprador);
      }
      context.push(route);
      return;
    }
    switch (notification.type) {
      case AppNotificationType.order:
        context.push('/orders');
      case AppNotificationType.promo:
        context.push('/coupons');
      case AppNotificationType.store:
        context.push('/store/kula');
      case AppNotificationType.system:
        context.push('/wallet');
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final mode = ref.watch(authProvider).activeMode;
    final audience = mode == AppMode.vendedor
        ? NotificationAudience.seller
        : NotificationAudience.buyer;
    final storeId = session?.storeId;
    final notifications = ref.watch(notificationsProvider).where((item) {
      final matchesAudience =
          item.audience == audience ||
          item.audience == NotificationAudience.both;
      if (!matchesAudience) return false;
      if (audience == NotificationAudience.seller &&
          item.storeId != null &&
          storeId != null) {
        return item.storeId == storeId;
      }
      return true;
    }).toList();
    final unread = notifications.where((item) => !item.read).length;
    final visible = _onlyUnread
        ? notifications.where((item) => !item.read).toList()
        : notifications;
    final forSeller = mode == AppMode.vendedor;

    return Scaffold(
      appBar: RizzAppBar(
        title: 'Notificações',
        actions: [
          if (unread > 0)
            TextButton(
              onPressed: () {
                ref.read(notificationsProvider.notifier).markAllRead();
                showRizzSnackBar(context, 'Todas as notificações foram lidas.');
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 36),
              ),
              child: const Text(
                'Marcar todas',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
      body: notifications.isEmpty
          ? EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'Sem notificações',
              message: forSeller
                  ? 'Quando entrarem encomendas ou houver novidades da loja, avisamos-te aqui.'
                  : 'Quando houver novidades sobre encomendas, lojas ou promoções, avisamos-te aqui.',
            )
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: forSeller ? RizzColors.ink : RizzColors.canvasDeep,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      forSeller
                          ? 'Notificações da loja'
                          : 'Notificações de comprador',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.3,
                        color: forSeller ? RizzColors.canvas : RizzColors.muted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    unread == 0
                        ? 'Estás em dia. Sem novidades por ler.'
                        : '$unread ${unread == 1 ? 'notificação por ler' : 'notificações por ler'}.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    RizzChip(
                      label: 'Todas (${notifications.length})',
                      selected: !_onlyUnread,
                      onTap: () => setState(() => _onlyUnread = false),
                    ),
                    const SizedBox(width: 8),
                    RizzChip(
                      label: 'Por ler ($unread)',
                      selected: _onlyUnread,
                      onTap: () => setState(() => _onlyUnread = true),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (visible.isEmpty)
                  const EmptyState(
                    compact: true,
                    icon: Icons.done_all_rounded,
                    title: 'Tudo lido',
                    message: 'Não tens notificações por ler. Bom trabalho!',
                  )
                else
                  for (final notification in visible) ...[
                    _NotificationTile(
                      notification: notification,
                      onTap: () => _open(notification),
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: notification.read ? RizzColors.card : RizzColors.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: notification.read ? RizzColors.line : RizzColors.ink,
              width: notification.read ? 1 : 1.2,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 13,
                              fontWeight: notification.read
                                  ? FontWeight.w700
                                  : FontWeight.w800,
                              color: RizzColors.ink,
                            ),
                          ),
                        ),
                        if (!notification.read)
                          Container(
                            width: 7,
                            height: 7,
                            decoration: const BoxDecoration(
                              color: RizzColors.ink,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.body,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      relativeTime(notification.date),
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: RizzColors.mutedLight,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
