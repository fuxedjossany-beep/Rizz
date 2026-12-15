import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/product.dart';
import '../../data/seller_data.dart';
import '../../state/auth.dart';

class SellerStatusChip extends StatelessWidget {
  const SellerStatusChip({super.key, required this.order});

  final SellerOrder order;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (order.status) {
      SellerOrderStatus.aPreparar => (RizzColors.sand, RizzColors.ink),
      SellerOrderStatus.emEmbalagem => (RizzColors.blueSoft, RizzColors.blue),
      SellerOrderStatus.aCaminho => (RizzColors.blueSoft, RizzColors.blue),
      SellerOrderStatus.entregue => (RizzColors.greenSoft, RizzColors.green),
      SellerOrderStatus.cancelado => (RizzColors.dangerSoft, RizzColors.danger),
    };
    return _Pill(
      background: background,
      foreground: foreground,
      label: order.status.label,
    );
  }
}

class SellerProductStatusChip extends StatelessWidget {
  const SellerProductStatusChip({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = product.paused
        ? (RizzColors.sand, RizzColors.ink)
        : product.soldOut
        ? (RizzColors.dangerSoft, RizzColors.danger)
        : (RizzColors.greenSoft, RizzColors.green);
    return _Pill(
      background: background,
      foreground: foreground,
      label: product.statusLabel,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.background,
    required this.foreground,
    required this.label,
  });

  final Color background;
  final Color foreground;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 10,
          fontWeight: FontWeight.w800,
          height: 1.1,
          color: foreground,
        ),
      ),
    );
  }
}

class SellerStatCard extends StatelessWidget {
  const SellerStatCard({
    super.key,
    required this.value,
    required this.label,
    required this.color,
    this.background = RizzColors.card,
  });

  final String value;
  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
              height: 1.1,
              color: color,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
              color: RizzColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class SellerAvatar extends StatelessWidget {
  const SellerAvatar({
    super.key,
    required this.name,
    this.size = 44,
    this.background = RizzColors.ink,
    this.foreground = RizzColors.canvas,
  });

  final String name;
  final double size;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initials(name),
        style: TextStyle(
          fontFamily: 'Sora',
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
          color: foreground,
        ),
      ),
    );
  }
}

class SellerPageHeading extends StatelessWidget {
  const SellerPageHeading({
    super.key,
    required this.title,
    this.subtitle = 'VENDEDOR',
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitle.toUpperCase(),
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                  color: RizzColors.muted,
                ),
              ),
              const SizedBox(height: 6),
              Text(title, style: Theme.of(context).textTheme.headlineLarge),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// The seller's round avatar, now the entry point to the account sheet.
class SellerAccountButton extends ConsumerWidget {
  const SellerAccountButton({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Semantics(
      button: true,
      label: 'Conta e modo vendedor',
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () =>
              showRizzSheet<void>(context, SellerAccountSheet(name: name)),
          child: SellerAvatar(name: name, size: size),
        ),
      ),
    );
  }
}

/// Account and mode switcher for the seller surface. It also gives sellers the
/// settings, notifications and help entries they previously could not reach.
class SellerAccountSheet extends ConsumerWidget {
  const SellerAccountSheet({super.key, required this.name});

  final String name;

  Future<void> _logout(
    BuildContext context,
    WidgetRef ref,
    NavigatorState navigator,
    GoRouter router,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Terminar sessão?'),
        content: const Text(
          'Vais sair da conta. A loja e os dados ficam guardados para a '
          'próxima visita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    ref.read(authProvider.notifier).logout();
    navigator.pop();
    router.go('/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).session;
    final storeName = session?.storeName ?? name;
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);

    void closeAnd(VoidCallback action) {
      navigator.pop();
      action();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SellerAvatar(name: storeName, size: 48),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      storeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: RizzColors.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        _Pill(
                          background: RizzColors.sand,
                          foreground: RizzColors.ink,
                          label: 'Modo vendedor',
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '· ${session?.storeStatus.label ?? 'Loja ativa'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: RizzColors.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          _AccountAction(
            label: 'Continuar como comprador',
            onTap: () {
              ref.read(authProvider.notifier).switchMode(AppMode.comprador);
              closeAnd(() => router.go('/'));
            },
          ),
          _AccountAction(
            label: 'Definições',
            onTap: () => closeAnd(() => router.push('/settings')),
          ),
          _AccountAction(
            label: 'Notificações',
            onTap: () => closeAnd(() => router.push('/notifications')),
          ),
          _AccountAction(
            label: 'Ajuda e suporte',
            onTap: () => closeAnd(() => router.push('/help')),
          ),
          const Divider(height: 1),
          _AccountAction(
            label: 'Terminar sessão',
            danger: true,
            onTap: () => _logout(context, ref, navigator, router),
          ),
        ],
      ),
    );
  }
}

class _AccountAction extends StatelessWidget {
  const _AccountAction({
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? RizzColors.danger : RizzColors.ink;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
            if (!danger)
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: RizzColors.mutedLight,
              ),
          ],
        ),
      ),
    );
  }
}
