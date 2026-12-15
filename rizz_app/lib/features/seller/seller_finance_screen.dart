import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/theme/rizz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/seller_data.dart';
import '../../state/auth.dart';
import '../../state/seller_providers.dart';
import 'seller_widgets.dart';

/// Money view for the store. Every number comes from the same orders the buyer
/// sees, so revenue, amounts waiting for delivery and available balance cannot
/// disagree with the order list.
class SellerFinanceScreen extends ConsumerWidget {
  const SellerFinanceScreen({super.key});

  Future<void> _requestWithdrawal(BuildContext context, int available) async {
    if (available <= 0) {
      showRizzSnackBar(
        context,
        'Ainda não há saldo disponível para levantamento.',
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pedir levantamento?'),
        content: Text(
          'Vais pedir o levantamento de ${formatKz(available)} para a tua '
          'conta bancária. O valor fica reservado até à confirmação do RIZZ.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Pedir'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    showRizzSnackBar(
      context,
      'Pedido de levantamento de ${formatKz(available)} registado.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orders = ref.watch(sellerOrdersProvider);
    final storeName =
        ref.watch(authProvider).session?.storeName ?? 'A tua loja';

    var revenue = 0;
    var available = 0;
    var inTransit = 0;
    var preparing = 0;
    for (final order in orders) {
      if (order.status == SellerOrderStatus.cancelado) continue;
      revenue += order.total;
      switch (order.status) {
        case SellerOrderStatus.entregue:
          available += order.total;
        case SellerOrderStatus.aCaminho:
          inTransit += order.total;
        case SellerOrderStatus.aPreparar:
        case SellerOrderStatus.emEmbalagem:
          preparing += order.total;
        case SellerOrderStatus.cancelado:
          break;
      }
    }

    final sorted = [...orders]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: const RizzAppBar(title: 'Finanças'),
      body: SafeArea(
        top: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
              decoration: BoxDecoration(
                color: RizzColors.ink,
                borderRadius: BorderRadius.circular(RizzRadii.panel),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DISPONÍVEL PARA LEVANTAMENTO',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.6,
                      color: Color(0xFFBDB6A7),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    formatKz(available),
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      height: 1.05,
                      color: RizzColors.canvas,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$storeName · encomendas entregues',
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF8A8578),
                    ),
                  ),
                  const SizedBox(height: 16),
                  RizzButton(
                    label: 'Pedir levantamento',
                    onPressed: () => _requestWithdrawal(context, available),
                    variant: RizzButtonVariant.secondary,
                    height: 46,
                    fontSize: 12.5,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _FinanceStat(
                    label: 'Receita total',
                    value: formatKz(revenue),
                    color: RizzColors.green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _FinanceStat(
                    label: 'Em preparação',
                    value: formatKz(preparing),
                    color: RizzColors.ink,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _FinanceStat(
                    label: 'A caminho',
                    value: formatKz(inTransit),
                    color: RizzColors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Text(
              'Movimentos por encomenda',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Cada linha mostra o valor que a loja recebe, incluindo a parte '
              'da entrega.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            if (sorted.isEmpty)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: RizzColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: RizzColors.line),
                ),
                child: Text(
                  'Ainda não há encomendas para esta loja.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              for (final order in sorted) ...[
                _FinanceRow(order: order),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _FinanceStat extends StatelessWidget {
  const _FinanceStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 13,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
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
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: RizzColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FinanceRow extends StatelessWidget {
  const _FinanceRow({required this.order});

  final SellerOrder order;

  @override
  Widget build(BuildContext context) {
    final cancelled = order.status == SellerOrderStatus.cancelado;
    return Material(
      color: RizzColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/seller/orders/${order.id}'),
        child: Container(
          padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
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
                      order.number,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: RizzColors.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${formatDateShort(order.createdAt)} · ${order.itemLabel}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatKz(order.total),
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: cancelled ? RizzColors.mutedLight : RizzColors.ink,
                      decoration: cancelled ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SellerStatusChip(order: order),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
