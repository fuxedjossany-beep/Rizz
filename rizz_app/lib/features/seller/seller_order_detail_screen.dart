import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/theme/rizz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/order.dart';
import '../../data/seller_data.dart';
import '../../state/seller_providers.dart';

class SellerOrderDetailScreen extends ConsumerWidget {
  const SellerOrderDetailScreen({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(sellerOrdersProvider);
    SellerOrder? found;
    for (final item in orders) {
      if (item.id == orderId) {
        found = item;
        break;
      }
    }
    final order = found;
    if (order == null) {
      return Scaffold(
        appBar: const RizzAppBar(title: 'Pedido'),
        body: SafeArea(
          top: false,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.receipt_long_outlined,
                    size: 34,
                    color: RizzColors.mutedLight,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pedido não encontrado.',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pode ter sido removido ou ainda não chegou a esta loja.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => context.go('/seller/orders'),
                    child: const Text('Voltar aos pedidos'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final preparing = order.status.isPreparing;
    final nextLabel = preparing
        ? 'Marcar como enviado'
        : order.status == SellerOrderStatus.aCaminho
        ? 'Marcar como entregue'
        : null;

    return Scaffold(
      appBar: RizzAppBar(title: 'Pedido ${order.number}'),
      body: SafeArea(
        top: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
          children: [
            _StatusCard(order: order),
            const SizedBox(height: 12),
            _DeliveryCard(order: order),
            const SizedBox(height: 12),
            _ItemsCard(order: order),
            const SizedBox(height: 12),
            _SummaryCard(order: order),
            const SizedBox(height: 16),
            _Timeline(order: order),
            const SizedBox(height: 20),
            if (nextLabel != null)
              RizzButton(
                label: nextLabel,
                onPressed: () {
                  final advanced = ref
                      .read(sellerOrdersProvider.notifier)
                      .advance(order.id);
                  if (advanced) {
                    showRizzSnackBar(
                      context,
                      preparing
                          ? 'Pedido ${order.number} marcado como enviado.'
                          : 'Pedido ${order.number} marcado como entregue.',
                    );
                  }
                },
                trailingIcon: Icons.check_rounded,
              )
            else
              RizzButton(
                label: order.status == SellerOrderStatus.entregue
                    ? 'Pedido entregue'
                    : 'Pedido cancelado',
                onPressed: null,
                icon: order.status == SellerOrderStatus.entregue
                    ? Icons.check_circle_outline_rounded
                    : Icons.cancel_outlined,
                variant: RizzButtonVariant.secondary,
              ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => context.go('/seller/orders'),
                style: TextButton.styleFrom(
                  foregroundColor: RizzColors.muted,
                  textStyle: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Voltar aos pedidos'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.order});

  final SellerOrder order;

  @override
  Widget build(BuildContext context) {
    final paid = order.paymentMethod != PaymentMethod.cash;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      decoration: BoxDecoration(
        color: RizzColors.ink,
        borderRadius: BorderRadius.circular(RizzRadii.panel),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: RizzColors.canvas,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  order.status.label,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: RizzColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: paid
                      ? RizzColors.green
                      : RizzColors.canvas.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  paid ? 'Pagamento recebido' : 'Pagamento na entrega',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: paid ? RizzColors.white : RizzColors.canvas,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Recebido ${order.receivedLabel}',
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: RizzColors.canvas,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            order.status == SellerOrderStatus.aPreparar ||
                    order.status == SellerOrderStatus.emEmbalagem
                ? 'Prepara e embala para a próxima entrega.'
                : order.status == SellerOrderStatus.aCaminho
                ? 'A caminho do cliente. Tudo tratado.'
                : order.status == SellerOrderStatus.entregue
                ? 'Entregue ao cliente. Obrigado!'
                : 'Pedido cancelado. Nada a preparar.',
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w500,
              height: 1.4,
              color: RizzColors.mutedLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.order});

  final SellerOrder order;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'ENTREGA',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                  color: RizzColors.mutedLight,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => showRizzSnackBar(
                  context,
                  'A ligar para ${order.customerName}…',
                ),
                icon: const Icon(
                  Icons.call_outlined,
                  size: 18,
                  color: RizzColors.ink,
                ),
                tooltip: 'Ligar ao cliente',
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            order.customerName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '${order.neighbourhood}, ${order.city}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(order.addressLine, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 6),
          Text(
            order.customerPhone,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: RizzColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.order});

  final SellerOrder order;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ARTIGOS (${order.itemCount})',
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.6,
              color: RizzColors.mutedLight,
            ),
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < order.items.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: RizzImage(
                    order.items[index].image,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.items[index].name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${order.items[index].variant} · Qtd ${order.items[index].quantity}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  formatKz(order.items[index].total),
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: RizzColors.ink,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.order});

  final SellerOrder order;

  @override
  Widget build(BuildContext context) {
    return _Panel(
      child: Column(
        children: [
          _SummaryRow(label: 'Subtotal', value: formatKz(order.subtotal)),
          const SizedBox(height: 8),
          _SummaryRow(label: 'Entrega', value: formatKz(order.deliveryFee)),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(color: RizzColors.line, height: 1),
          ),
          _SummaryRow(
            label: 'Total pago',
            value: formatKz(order.total),
            emphasised: true,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasised = false,
  });

  final String label;
  final String value;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: emphasised ? 13 : 12,
            fontWeight: emphasised ? FontWeight.w800 : FontWeight.w600,
            color: emphasised ? RizzColors.ink : RizzColors.muted,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontFamily: emphasised ? 'Sora' : 'Manrope',
            fontSize: emphasised ? 16 : 12.5,
            fontWeight: FontWeight.w800,
            color: RizzColors.ink,
          ),
        ),
      ],
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.order});

  final SellerOrder order;

  @override
  Widget build(BuildContext context) {
    final reached = switch (order.status) {
      SellerOrderStatus.aPreparar => 1,
      SellerOrderStatus.emEmbalagem => 1,
      SellerOrderStatus.aCaminho => 2,
      SellerOrderStatus.entregue => 3,
      SellerOrderStatus.cancelado => 0,
    };
    final labels = [
      order.paymentMethod == PaymentMethod.cash ? 'A pagar' : 'Pago',
      'Enviado',
      'Entregue',
    ];
    return _Panel(
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++) ...[
            if (index > 0)
              Expanded(
                child: Container(
                  height: 2,
                  margin: const EdgeInsets.only(bottom: 18),
                  color: index < reached ? RizzColors.ink : RizzColors.line,
                ),
              ),
            Column(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: index < reached
                        ? RizzColors.ink
                        : RizzColors.canvasDeep,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: index < reached ? RizzColors.ink : RizzColors.line,
                    ),
                  ),
                  child: Icon(
                    index < reached ? Icons.check_rounded : Icons.circle,
                    size: index < reached ? 13 : 6,
                    color: index < reached
                        ? RizzColors.canvas
                        : RizzColors.mutedLight,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  labels[index],
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10,
                    fontWeight: index < reached
                        ? FontWeight.w800
                        : FontWeight.w600,
                    color: index < reached
                        ? RizzColors.ink
                        : RizzColors.mutedLight,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RizzColors.line),
      ),
      child: child,
    );
  }
}
