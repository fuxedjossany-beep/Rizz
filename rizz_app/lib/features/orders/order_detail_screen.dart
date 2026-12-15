import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/order.dart';
import '../../state/providers.dart';
import 'orders_screen.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  void _reorder(BuildContext context, WidgetRef ref, Order order) {
    final catalog = ref.read(catalogProvider);
    final cart = ref.read(cartProvider.notifier);
    var added = 0;
    for (final item in order.items) {
      final product = catalog.productById(item.productId);
      if (product == null) continue;
      final store = catalog.storeById(product.storeId);
      cart.add(
        product,
        store,
        size: item.size,
        color: item.color,
        quantity: item.quantity,
      );
      added++;
    }
    HapticFeedback.selectionClick();
    if (added == 0) {
      showRizzSnackBar(
        context,
        'Estes artigos já não estão disponíveis.',
        error: true,
      );
      return;
    }
    showRizzSnackBar(
      context,
      '$added ${added == 1 ? 'artigo adicionado' : 'artigos adicionados'} ao carrinho.',
      actionLabel: 'Ver carrinho',
      onAction: () => context.go('/cart'),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Order? order;
    for (final item in ref.watch(ordersProvider)) {
      if (item.id == orderId) {
        order = item;
        break;
      }
    }

    if (order == null) {
      return Scaffold(
        appBar: const RizzAppBar(title: 'Encomenda'),
        body: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Encomenda não encontrada',
          message: 'Esta encomenda já não está disponível na tua conta.',
          actionLabel: 'Ver encomendas',
          onAction: () => context.go('/orders'),
        ),
      );
    }

    final current = order;
    final isCancelled = current.status == OrderStatus.cancelled;

    return Scaffold(
      appBar: RizzAppBar(
        title: current.number,
        actions: [
          RizzIconButton(
            icon: Icons.support_agent_rounded,
            size: 38,
            iconSize: 18,
            onTap: () => context.push('/help'),
            tooltip: 'Ajuda',
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          _StatusHero(order: current),
          const SizedBox(height: 20),
          Text(
            'Acompanha o teu pedido',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          _Timeline(order: current),
          const SizedBox(height: 24),
          Row(
            children: [
              Text('Artigos', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              Text(
                '${current.itemCount} ${current.itemCount == 1 ? 'artigo' : 'artigos'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RizzColors.card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: RizzColors.line),
            ),
            child: Column(
              children: [
                for (var index = 0; index < current.items.length; index++) ...[
                  if (index > 0) const Divider(height: 22),
                  _OrderItemRow(item: current.items[index]),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text('Entrega', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          _AddressCard(order: current),
          const SizedBox(height: 22),
          Text('Pagamento', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          _PaymentSummary(order: current),
          const SizedBox(height: 22),
          if (!isCancelled) ...[
            RizzButton(
              label: 'Repetir compra',
              icon: Icons.refresh_rounded,
              onPressed: () => _reorder(context, ref, current),
            ),
            const SizedBox(height: 10),
          ],
          RizzButton(
            label: 'Preciso de ajuda',
            variant: RizzButtonVariant.secondary,
            icon: Icons.chat_bubble_outline_rounded,
            onPressed: () => context.push('/help'),
          ),
        ],
      ),
    );
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final (title, message) = switch (order.status) {
      OrderStatus.processing => (
        'Estamos a preparar tudo',
        'As lojas estão a embalar os teus artigos. Avisamos-te assim que seguirem.',
      ),
      OrderStatus.shipped => (
        'O teu pedido está a caminho',
        'O estafeta vai a caminho de ${order.address.neighborhood}. Mantém o telemóvel por perto.',
      ),
      OrderStatus.delivered => (
        'Entregue com sucesso',
        'Esperamos que gostes. Tens 14 dias para devolver, sem custos.',
      ),
      OrderStatus.cancelled => (
        'Encomenda cancelada',
        'Esta encomenda foi cancelada. Se pagaste, o reembolso já está a ser tratado.',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: RizzColors.ink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: StatusChip(status: order.status),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 21,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.6,
              height: 1.15,
              color: RizzColors.canvas,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.45,
              color: RizzColors.canvas.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: RizzColors.canvas.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.event_outlined,
                  size: 15,
                  color: RizzColors.canvas,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.status == OrderStatus.delivered
                        ? 'Entregue em ${formatDateShort(order.events.last.date)}'
                        : 'Previsão de entrega: ${formatDateShort(order.createdAt.add(const Duration(days: 2)))}',
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: RizzColors.canvas,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        children: [
          for (var index = 0; index < order.events.length; index++)
            _TimelineRow(
              event: order.events[index],
              isLast: index == order.events.length - 1,
              isCurrent:
                  index == order.events.lastIndexWhere((event) => event.done),
            ),
        ],
      ),
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.event,
    required this.isLast,
    required this.isCurrent,
  });

  final OrderEvent event;
  final bool isLast;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final active = event.done;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: active ? RizzColors.ink : RizzColors.card,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: active ? RizzColors.ink : RizzColors.line,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    active ? Icons.check_rounded : Icons.circle,
                    size: active ? 12 : 6,
                    color: active ? RizzColors.canvas : RizzColors.mutedLight,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: active ? RizzColors.ink : RizzColors.line,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 12 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          event.title,
                          style: TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: active
                                ? RizzColors.ink
                                : RizzColors.mutedLight,
                          ),
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: RizzColors.sand,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const Text(
                            'AGORA',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 7.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: RizzColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    event.subtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatDateTime(event.date),
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: RizzColors.mutedLight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderItemRow extends StatelessWidget {
  const _OrderItemRow({required this.item});

  final OrderItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => context.push('/product/${item.productId}'),
          child: Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: RizzColors.imageBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: RizzImage(
              item.image,
              fit: BoxFit.contain,
              errorIconSize: 18,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                '${item.storeName} · ${item.variantLabel.isEmpty ? 'Tamanho único' : item.variantLabel}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                '${item.quantity} × ${formatKz(item.unitPrice)}',
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: RizzColors.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          formatKz(item.total),
          style: const TextStyle(
            fontFamily: 'Sora',
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
            color: RizzColors.ink,
          ),
        ),
      ],
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RizzColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${order.address.label} · ${order.address.name}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  order.address.fullLine,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  order.address.cityLine,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 3),
                Text(
                  order.address.phone,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentSummary extends StatelessWidget {
  const _PaymentSummary({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        children: [
          _Row(label: 'Método', value: order.paymentMethod.label),
          if (order.couponCode != null) ...[
            const SizedBox(height: 8),
            _Row(label: 'Cupão', value: order.couponCode!),
          ],
          const SizedBox(height: 8),
          _Row(label: 'Subtotal', value: formatKz(order.subtotal)),
          if (order.discount > 0) ...[
            const SizedBox(height: 8),
            _Row(
              label: 'Desconto',
              value: '-${formatKz(order.discount)}',
              highlight: true,
            ),
          ],
          const SizedBox(height: 8),
          _Row(
            label: 'Entrega',
            value: order.delivery == 0 ? 'Grátis' : formatKz(order.delivery),
            highlight: order.delivery == 0,
          ),
          const Divider(height: 24),
          Row(
            children: [
              Text('Total', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              Text(
                formatKz(order.total),
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  color: RizzColors.ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontSize: 12.5),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: highlight ? RizzColors.green : RizzColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
