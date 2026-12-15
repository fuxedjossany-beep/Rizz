import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/quantity_stepper.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/cart.dart';
import '../../state/providers.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  final TextEditingController _couponController = TextEditingController();
  bool _couponExpanded = false;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    final result = ref
        .read(cartProvider.notifier)
        .applyCoupon(_couponController.text);
    showRizzSnackBar(context, result.message, error: !result.success);
    if (result.success) {
      _couponController.clear();
      FocusScope.of(context).unfocus();
    }
  }

  void _clearCart() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Esvaziar carrinho?'),
        content: const Text(
          'Os artigos vão sair do carrinho. Podes sempre voltar a adicioná-los.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              ref.read(cartProvider.notifier).clear();
              Navigator.of(dialogContext).pop();
            },
            child: const Text(
              'Esvaziar',
              style: TextStyle(color: RizzColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final addresses = ref.watch(addressesProvider);
    final defaultAddress = addresses.isEmpty
        ? null
        : addresses.firstWhere(
            (address) => address.isDefault,
            orElse: () => addresses.first,
          );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: cart.isEmpty
            ? Column(
                children: [
                  _CartHeader(count: 0),
                  Expanded(
                    child: EmptyState(
                      icon: Icons.shopping_bag_outlined,
                      title: 'O teu carrinho está vazio',
                      message: 'Ainda não escolheste nada. Explora as novidades e encontra a tua próxima peça.',
                      actionLabel: 'Explorar produtos',
                      onAction: () => context.go('/explore'),
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  _CartHeader(count: cart.itemCount, onClear: _clearCart),
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                      children: [
                        _AddressPill(
                          addressLabel: defaultAddress?.label,
                          addressLine: defaultAddress == null
                              ? 'Adicionar endereço de entrega'
                              : '${defaultAddress.neighborhood}, ${defaultAddress.city}',
                          onTap: () => context.push('/addresses'),
                        ),
                        const SizedBox(height: 16),
                        for (final storeId in cart.storeIds) ...[
                          _StoreGroup(
                            storeId: storeId,
                            lines: cart.linesForStore(storeId),
                            deliveryFee: cart.deliveryByStore[storeId] ?? 0,
                            storeName: cart.lines
                                .firstWhere((line) => line.storeId == storeId)
                                .storeName,
                          ),
                          const SizedBox(height: 14),
                        ],
                        const SizedBox(height: 4),
                        _CouponSection(
                          expanded: _couponExpanded,
                          controller: _couponController,
                          cart: cart,
                          onToggle: () => setState(
                            () => _couponExpanded = !_couponExpanded,
                          ),
                          onApply: _applyCoupon,
                        ),
                        const SizedBox(height: 16),
                        _SummaryCard(cart: cart),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Icon(
                              Icons.lock_outline_rounded,
                              size: 14,
                              color: RizzColors.muted,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Pagamento seguro. Os teus dados estão protegidos.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  _CheckoutBar(cart: cart),
                ],
              ),
      ),
    );
  }
}

class _CartHeader extends StatelessWidget {
  const _CartHeader({required this.count, this.onClear});

  final int count;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'O teu carrinho',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 2),
                Text(
                  '$count ${count == 1 ? 'artigo' : 'artigos'}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (onClear != null)
            TextButton(
              onPressed: onClear,
              style: TextButton.styleFrom(
                foregroundColor: RizzColors.muted,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 36),
              ),
              child: const Text(
                'Limpar',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AddressPill extends StatelessWidget {
  const _AddressPill({
    required this.addressLabel,
    required this.addressLine,
    required this.onTap,
  });

  final String? addressLabel;
  final String addressLine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RizzColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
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
                      addressLabel == null
                          ? 'Entrega'
                          : 'Entregar em ${addressLabel!}',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      addressLine,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: RizzColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreGroup extends ConsumerWidget {
  const _StoreGroup({
    required this.storeId,
    required this.lines,
    required this.deliveryFee,
    required this.storeName,
  });

  final String storeId;
  final List<CartLine> lines;
  final int deliveryFee;
  final String storeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(catalogProvider).storeById(storeId);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        children: [
          Row(
            children: [
              StoreAvatar(
                initials: store.initials,
                color: colorFromHex(store.colorHex),
                size: 30,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  storeName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 6),
              if (store.verified) const VerifiedBadge(compact: true),
              const Spacer(),
              GestureDetector(
                onTap: () => context.push('/store/$storeId'),
                child: const Text(
                  'Ver loja',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: RizzColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var index = 0; index < lines.length; index++) ...[
            if (index > 0) const Divider(height: 20),
            _CartLineTile(line: lines[index]),
          ],
          const Divider(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(
                  deliveryFee == 0
                      ? 'Entrega grátis nesta loja'
                      : 'Entrega · 1–3 dias úteis',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
              Text(
                deliveryFee == 0 ? 'Grátis' : formatKz(deliveryFee),
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: deliveryFee == 0 ? RizzColors.green : RizzColors.ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CartLineTile extends ConsumerWidget {
  const _CartLineTile({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(catalogProvider).productById(line.productId);
    final stock = product?.stock ?? line.quantity;
    final maxQuantity = stock < 1 ? 1 : stock;
    final overStock = line.quantity > stock;
    final unavailable =
        product == null || product.paused || (product.soldOut && stock <= 0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => context.push('/product/${line.productId}'),
          child: Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: RizzColors.imageBg,
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.all(6),
            child: RizzImage(
              line.image,
              fit: BoxFit.contain,
              errorIconSize: 20,
            ),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => context.push('/product/${line.productId}'),
                      child: Text(
                        line.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: RizzColors.ink,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ref.read(cartProvider.notifier).remove(line);
                      showRizzSnackBar(
                        context,
                        '${line.name} removido.',
                        actionLabel: 'Desfazer',
                        onAction: () =>
                            ref.read(cartProvider.notifier).addSnapshot(line),
                      );
                    },
                    child: const Padding(
                      padding: EdgeInsets.only(left: 6, top: 1),
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: RizzColors.mutedLight,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                line.variantLabel.isEmpty ? 'Tamanho único' : line.variantLabel,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (unavailable || overStock) ...[
                const SizedBox(height: 3),
                Text(
                  unavailable
                      ? 'Indisponível — remove para continuar'
                      : 'Só ${stock == 1 ? 'resta 1 unidade' : 'restam $stock unidades'}',
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: RizzColors.danger,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    formatKz(line.total),
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: RizzColors.ink,
                    ),
                  ),
                  const Spacer(),
                  QuantityStepper(
                    value: line.quantity,
                    compact: true,
                    max: maxQuantity,
                    onChanged: (value) => ref
                        .read(cartProvider.notifier)
                        .updateQuantity(
                          line.productId,
                          line.size,
                          line.color,
                          value,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CouponSection extends ConsumerWidget {
  const _CouponSection({
    required this.expanded,
    required this.controller,
    required this.cart,
    required this.onToggle,
    required this.onApply,
  });

  final bool expanded;
  final TextEditingController controller;
  final CartState cart;
  final VoidCallback onToggle;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final coupon = cart.coupon;
    if (coupon != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: RizzColors.greenSoft,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: RizzColors.green.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coupon.code,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: RizzColors.green,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    coupon.description,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w500,
                      color: RizzColors.green,
                    ),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => ref.read(cartProvider.notifier).removeCoupon(),
              child: const Icon(
                Icons.close_rounded,
                size: 17,
                color: RizzColors.green,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Tens um cupão? Aplica aqui',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Icon(
                  expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: RizzColors.muted,
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        hintText: 'Ex.: RIZZ10',
                        isDense: true,
                      ),
                      onSubmitted: (_) => onApply(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 92,
                    child: RizzButton(
                      label: 'Aplicar',
                      onPressed: onApply,
                      height: 48,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Experimenta RIZZ10, BEMVINDO ou FRETEGRATIS.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.cart});

  final CartState cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumo do pedido',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 14),
          _SummaryRow(
            label:
                'Subtotal (${cart.itemCount} ${cart.itemCount == 1 ? 'artigo' : 'artigos'})',
            value: formatKz(cart.subtotal),
          ),
          if (cart.discount > 0) ...[
            const SizedBox(height: 8),
            _SummaryRow(
              label: 'Desconto ${cart.couponCode ?? ''}',
              value: '-${formatKz(cart.discount)}',
              highlight: true,
            ),
          ],
          const SizedBox(height: 8),
          _SummaryRow(
            label:
                'Entrega (${cart.storeCount} ${cart.storeCount == 1 ? 'loja' : 'lojas'})',
            value: cart.deliveryTotal == 0
                ? 'Grátis'
                : formatKz(cart.deliveryTotal),
            highlight: cart.deliveryTotal == 0,
          ),
          const Divider(height: 24),
          Row(
            children: [
              Text('Total', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              Text(
                formatKz(cart.total),
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.7,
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
        Text(
          value,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            color: highlight ? RizzColors.green : RizzColors.ink,
          ),
        ),
      ],
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.cart});

  final CartState cart;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      decoration: const BoxDecoration(
        color: RizzColors.surface,
        border: Border(top: BorderSide(color: RizzColors.line)),
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: RizzColors.muted,
                ),
              ),
              Text(
                formatKz(cart.total),
                style: const TextStyle(
                  fontFamily: 'Sora',
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: RizzColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: RizzButton(
              label: 'Continuar para pagamento',
              trailingIcon: Icons.arrow_forward_rounded,
              onPressed: () => context.push('/checkout'),
              height: 50,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
