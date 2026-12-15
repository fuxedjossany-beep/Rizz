import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../data/models/order.dart';
import '../../state/providers.dart';

class OrderSuccessScreen extends ConsumerWidget {
  const OrderSuccessScreen({super.key, required this.orderId});

  final String orderId;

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
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Encomenda não encontrada.',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                RizzButton(
                  label: 'Voltar ao início',
                  onPressed: () => context.go('/'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final current = order;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: -80,
              right: -70,
              child: _Glow(
                color: RizzColors.canvas.withValues(alpha: 0.06),
                size: 240,
              ),
            ),
            Positioned(
              bottom: 40,
              left: -90,
              child: _Glow(
                color: RizzColors.green.withValues(alpha: 0.08),
                size: 220,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
              child: Column(
                children: [
                  Align(
                    alignment: Alignment.centerRight,
                    child: RizzIconButton(
                      icon: Icons.close_rounded,
                      onTap: () => context.go('/'),
                      tooltip: 'Fechar',
                    ),
                  ),
                  const Spacer(),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.4, end: 1),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.elasticOut,
                    builder: (context, value, child) =>
                        Transform.scale(scale: value, child: child),
                    child: Container(
                      width: 108,
                      height: 108,
                      decoration: const BoxDecoration(
                        color: RizzColors.ink,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_rounded,
                        size: 52,
                        color: RizzColors.canvas,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Encomenda confirmada',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Obrigado, ${ref.watch(profileProvider).firstName}. A tua encomenda '
                    '${current.number} já está a ser preparada.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: RizzColors.muted),
                  ),
                  const SizedBox(height: 26),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: RizzColors.card,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: RizzColors.line),
                    ),
                    child: Column(
                      children: [
                        _InfoRow(
                          label: 'Número',
                          value: current.number,
                          bold: true,
                        ),
                        const Divider(height: 20),
                        _InfoRow(
                          label: 'Entrega prevista',
                          value: formatDateShort(
                            current.createdAt.add(const Duration(days: 2)),
                          ),
                        ),
                        const Divider(height: 20),
                        _InfoRow(
                          label: 'Entregar em',
                          value:
                              '${current.address.label} · ${current.address.neighborhood}',
                        ),
                        const Divider(height: 20),
                        _InfoRow(
                          label: 'Pagamento',
                          value: current.paymentMethod.label,
                        ),
                        const Divider(height: 20),
                        _InfoRow(
                          label: 'Total',
                          value: formatKz(current.total),
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  RizzButton(
                    label: 'Ver encomenda',
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () =>
                        context.pushReplacement('/orders/${current.id}'),
                  ),
                  const SizedBox(height: 10),
                  RizzButton(
                    label: 'Continuar a comprar',
                    variant: RizzButtonVariant.secondary,
                    onPressed: () => context.go('/'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: bold ? 'Sora' : 'Manrope',
              fontSize: bold ? 12.5 : 12,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w700,
              color: RizzColors.ink,
            ),
          ),
        ),
      ],
    );
  }
}
