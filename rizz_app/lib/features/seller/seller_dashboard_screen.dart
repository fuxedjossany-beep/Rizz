import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/theme/rizz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/seller_data.dart';
import '../../state/auth.dart';
import '../../state/providers.dart';
import '../../state/seller_providers.dart';
import 'seller_widgets.dart';

class SellerDashboardScreen extends ConsumerWidget {
  const SellerDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final session = ref.watch(authProvider).session;
    final orders = ref.watch(sellerOrdersProvider);
    final pending = orders.where((order) => order.status.isPreparing).toList();
    final onTheWay = orders
        .where((order) => order.status == SellerOrderStatus.aCaminho)
        .length;
    final revenue = orders.fold(0, (sum, order) => sum + order.total);
    final available = orders
        .where((order) => order.status == SellerOrderStatus.entregue)
        .fold(0, (sum, order) => sum + order.total);
    final lowStock = ref
        .watch(sellerProductsProvider)
        .where((product) => product.active && product.stock <= 3)
        .toList();
    final paused = ref
        .watch(sellerProductsProvider)
        .where((product) => product.paused)
        .toList();
    final attentionCount = pending.length + lowStock.length + paused.length;
    final storeName = session?.storeName ?? 'A minha loja';
    final today = formatDateLong(DateTime.now())
        .split(' de ')
        .take(2)
        .join(' de ');

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Resumo', style: theme.textTheme.headlineLarge),
                      const SizedBox(height: 2),
                      Text(
                        'Hoje, $today',
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: RizzColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                SellerAccountButton(name: storeName, size: 44),
              ],
            ),
            const SizedBox(height: 16),
            _RevenueCard(
              revenue: revenue,
              available: available,
              orderCount: orders.length,
              storeName: storeName,
              onOpenFinance: () => context.push('/seller/finance'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SellerStatCard(
                    value: '${orders.length}',
                    label: 'Pedidos',
                    color: RizzColors.ink,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SellerStatCard(
                    value: '${pending.length}',
                    label: 'A preparar',
                    color: RizzColors.ink,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SellerStatCard(
                    value: '$onTheWay',
                    label: 'A caminho',
                    color: RizzColors.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: RizzButton(
                    label: 'Novo produto',
                    onPressed: () => context.push('/seller/products/new'),
                    icon: Icons.add_rounded,
                    height: 48,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: RizzButton(
                    label: 'Ver pedidos',
                    onPressed: () => context.go('/seller/orders'),
                    variant: RizzButtonVariant.secondary,
                    height: 48,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Text('Precisam de atenção', style: theme.textTheme.titleLarge),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: RizzColors.sand,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '$attentionCount',
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      color: RizzColors.ink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (attentionCount == 0)
              const _EmptyAttention()
            else ...[
              for (final product in lowStock) ...[
                _AttentionTile(
                  title: product.name,
                  subtitle:
                      'Resta ${product.stock} ${product.stock == 1 ? 'unidade' : 'unidades'}',
                  actionLabel: 'Repor',
                  actionBackground: RizzColors.ink,
                  actionForeground: RizzColors.canvas,
                  onTap: () => context.go('/seller/products'),
                ),
                const SizedBox(height: 8),
              ],
              for (final order in pending.take(2)) ...[
                _AttentionTile(
                  title: 'Pedido ${order.number}',
                  subtitle: '${order.customerName} · ${order.itemLabel}',
                  actionLabel: 'Marcar enviado',
                  actionBackground: RizzColors.ink,
                  actionForeground: RizzColors.canvas,
                  onTap: () {
                    ref.read(sellerOrdersProvider.notifier).advance(order.id);
                    showRizzSnackBar(
                      context,
                      'Pedido ${order.number} marcado como enviado.',
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
              for (final product in paused.take(1)) ...[
                _AttentionTile(
                  title: product.name,
                  subtitle: 'Produto pausado',
                  actionLabel: 'Ativar',
                  actionBackground: RizzColors.card,
                  actionForeground: RizzColors.ink,
                  actionBorder: true,
                  onTap: () {
                    ref
                        .read(catalogProductsProvider.notifier)
                        .setPaused(product.id, false);
                    showRizzSnackBar(
                      context,
                      '"${product.name}" ativo na loja.',
                    );
                  },
                ),
                const SizedBox(height: 8),
              ],
            ],
            const SizedBox(height: 8),
            Material(
              color: RizzColors.greenSoft,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.go('/seller/store'),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFC9DFD2)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (session?.storeOpen ?? true)
                                  ? 'Loja aberta'
                                  : 'Loja fechada',
                              style: const TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: RizzColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              (session?.storeOpen ?? true)
                                  ? '$storeName · visível no marketplace'
                                  : '$storeName · oculta para compradores',
                              style: const TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                                color: RizzColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Text(
                        'Ver loja',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: RizzColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RevenueCard extends StatelessWidget {
  const _RevenueCard({
    required this.revenue,
    required this.available,
    required this.orderCount,
    required this.storeName,
    required this.onOpenFinance,
  });

  final int revenue;
  final int available;
  final int orderCount;
  final String storeName;
  final VoidCallback onOpenFinance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      decoration: BoxDecoration(
        color: RizzColors.ink,
        borderRadius: BorderRadius.circular(RizzRadii.panel),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RECEITA ESTE MÊS',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 8.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
              color: Color(0xFFBDB6A7),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formatKz(revenue),
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 27,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              height: 1.05,
              color: RizzColors.canvas,
            ),
          ),
          const SizedBox(height: 6),
          const SizedBox(
            height: 42,
            width: double.infinity,
            child: CustomPaint(painter: _RevenuePainter()),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Disponível para levantamento',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFBDB6A7),
                  ),
                ),
              ),
              Text(
                formatKz(available),
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: RizzColors.canvas,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onOpenFinance,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ver finanças',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFBDB6A7),
                  ),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: Color(0xFFBDB6A7),
                ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$orderCount pedidos · $storeName',
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
              color: Color(0xFFBDB6A7),
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenuePainter extends CustomPainter {
  const _RevenuePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final baseline = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height - 1),
      Offset(size.width, size.height - 1),
      baseline,
    );

    final path = Path()
      ..moveTo(0, size.height * 0.82)
      ..cubicTo(
        size.width * 0.08,
        size.height * 0.75,
        size.width * 0.1,
        size.height * 0.62,
        size.width * 0.17,
        size.height * 0.66,
      )
      ..cubicTo(
        size.width * 0.26,
        size.height * 0.72,
        size.width * 0.3,
        size.height * 0.42,
        size.width * 0.4,
        size.height * 0.5,
      )
      ..cubicTo(
        size.width * 0.5,
        size.height * 0.58,
        size.width * 0.55,
        size.height * 0.3,
        size.width * 0.66,
        size.height * 0.32,
      )
      ..cubicTo(
        size.width * 0.76,
        size.height * 0.34,
        size.width * 0.8,
        size.height * 0.12,
        size.width * 0.9,
        size.height * 0.18,
      )
      ..cubicTo(
        size.width * 0.96,
        size.height * 0.21,
        size.width * 0.97,
        size.height * 0.08,
        size.width,
        size.height * 0.1,
      );

    final stroke = Paint()
      ..color = RizzColors.orange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AttentionTile extends StatelessWidget {
  const _AttentionTile({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.actionBackground,
    required this.actionForeground,
    required this.onTap,
    this.actionBorder = false,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final Color actionBackground;
  final Color actionForeground;
  final VoidCallback onTap;
  final bool actionBorder;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RizzColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RizzColors.line),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w800,
                      color: RizzColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: RizzColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: actionBackground,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(999),
                side: actionBorder
                    ? const BorderSide(color: RizzColors.line)
                    : BorderSide.none,
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  child: Text(
                    actionLabel,
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: actionForeground,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyAttention extends StatelessWidget {
  const _EmptyAttention();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RizzColors.greenSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 20,
            color: RizzColors.green,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Tudo em dia. Não há pedidos à espera de preparação.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: RizzColors.green,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
