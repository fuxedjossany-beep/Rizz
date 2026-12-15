import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/coupon.dart';
import '../../state/providers.dart';
import '../../state/seller_settings.dart';

class CouponsScreen extends ConsumerWidget {
  const CouponsScreen({super.key});

  void _copy(BuildContext context, Coupon coupon) {
    Clipboard.setData(ClipboardData(text: coupon.code));
    HapticFeedback.selectionClick();
    showRizzSnackBar(context, 'Código ${coupon.code} copiado.');
  }

  void _use(BuildContext context, WidgetRef ref, Coupon coupon) {
    final cart = ref.read(cartProvider);
    if (cart.isEmpty) {
      showRizzSnackBar(
        context,
        'Adiciona artigos ao carrinho para usares este cupão.',
        actionLabel: 'Explorar',
        onAction: () => context.go('/explore'),
      );
      return;
    }
    final result = ref.read(cartProvider.notifier).applyCoupon(coupon.code);
    showRizzSnackBar(context, result.message, error: !result.success);
    if (result.success) context.go('/cart');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final coupons = [
      ...kCoupons.values,
      ...ref
          .watch(sellerPromotionsProvider)
          .where((promotion) => promotion.active)
          .map((promotion) => promotion.toCoupon()),
    ];

    return Scaffold(
      appBar: const RizzAppBar(title: 'Cupões'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: RizzColors.ink,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: RizzColors.canvas.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.local_offer_outlined,
                    size: 21,
                    color: RizzColors.canvas,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${coupons.length} cupões para ti',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.4,
                          color: RizzColors.canvas,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Aplica no carrinho antes de finalizar a compra.',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: RizzColors.canvas.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (cart.coupon != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(
                color: RizzColors.greenSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: RizzColors.green.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 17,
                    color: RizzColors.green,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${cart.coupon!.code} está aplicado ao teu carrinho.',
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: RizzColors.green,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      ref.read(cartProvider.notifier).removeCoupon();
                      showRizzSnackBar(context, 'Cupão removido.');
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: RizzColors.green,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      minimumSize: const Size(0, 30),
                    ),
                    child: const Text(
                      'Remover',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 20),
          for (final coupon in coupons) ...[
            _CouponCard(
              coupon: coupon,
              applied: cart.couponCode == coupon.code,
              onCopy: () => _copy(context, coupon),
              onUse: () => _use(context, ref, coupon),
            ),
            const SizedBox(height: 14),
          ],
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline_rounded,
                size: 14,
                color: RizzColors.muted,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Os cupões não são acumuláveis. Cada encomenda pode usar um cupão de cada vez.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontSize: 10.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({
    required this.coupon,
    required this.applied,
    required this.onCopy,
    required this.onUse,
  });

  final Coupon coupon;
  final bool applied;
  final VoidCallback onCopy;
  final VoidCallback onUse;

  String get _value => switch (coupon.type) {
    CouponType.percent => '${coupon.value}%',
    CouponType.fixed => formatNumber(coupon.value),
    CouponType.freeShipping => 'Grátis',
  };

  String get _valueSuffix => switch (coupon.type) {
    CouponType.percent => 'OFF',
    CouponType.fixed => 'Kz',
    CouponType.freeShipping => 'entrega',
  };

  String get _condition => switch (coupon.type) {
    CouponType.freeShipping => 'Em todas as lojas',
    CouponType.fixed => 'Mínimo ${formatKz(coupon.minSubtotal)}',
    CouponType.percent => 'Sem valor mínimo',
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: applied ? RizzColors.green : RizzColors.line,
          width: applied ? 1.4 : 1,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 72,
                  height: 78,
                  decoration: BoxDecoration(
                    color: applied ? RizzColors.greenSoft : RizzColors.sand,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _value,
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: coupon.type == CouponType.fixed ? 18 : 22,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.9,
                          height: 1,
                          color: applied ? RizzColors.green : RizzColors.ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _valueSuffix.toUpperCase(),
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                          color: applied ? RizzColors.green : RizzColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coupon.description,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 12,
                            color: RizzColors.muted,
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              _condition,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 9),
                      GestureDetector(
                        onTap: onCopy,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: RizzColors.canvas,
                            borderRadius: BorderRadius.circular(7),
                            border: Border.all(
                              color: RizzColors.line,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                coupon.code,
                                style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6,
                                  color: RizzColors.ink,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.copy_rounded,
                                size: 11,
                                color: RizzColors.muted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Row(
              children: [
                if (applied)
                  const Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 15,
                        color: RizzColors.green,
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Aplicado',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: RizzColors.green,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    'Válido na tua próxima compra',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                const Spacer(),
                if (!applied)
                  SizedBox(
                    width: 128,
                    child: RizzButton(
                      label: 'Usar cupão',
                      onPressed: onUse,
                      variant: RizzButtonVariant.secondary,
                      height: 38,
                      fontSize: 11.5,
                    ),
                  )
                else
                  TextButton(
                    onPressed: () => context.go('/cart'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      minimumSize: const Size(0, 32),
                    ),
                    child: const Text(
                      'Ver carrinho',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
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
