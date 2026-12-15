import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/theme/rizz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/coupon.dart';
import '../../state/auth.dart';
import '../../state/seller_settings.dart';

/// Seller campaigns. Codes created here are real: the cart looks them up, so a
/// buyer can use them at checkout.
class SellerPromotionsScreen extends ConsumerWidget {
  const SellerPromotionsScreen({super.key});

  Future<void> _create(
    BuildContext context,
    WidgetRef ref,
    String storeId,
  ) async {
    final draft = await showRizzSheet<_PromoDraft>(
      context,
      const _PromoSheet(),
    );
    if (draft == null || !context.mounted) return;
    final added = ref
        .read(sellerPromotionsProvider.notifier)
        .add(
          storeId: storeId,
          code: draft.code,
          description: draft.description,
          type: draft.type,
          value: draft.value,
          minSubtotal: draft.minSubtotal,
        );
    showRizzSnackBar(
      context,
      added
          ? 'Promoção ${draft.code} criada. Já pode ser usada no checkout.'
          : 'Esse código já está em uso.',
      error: !added,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authProvider).session;
    final storeId = session?.storeId;
    final promotions = ref.watch(sellerPromotionsProvider);
    final mine = promotions.where((item) => item.storeId == storeId).toList();
    final active = mine.where((item) => item.active).length;

    return Scaffold(
      appBar: const RizzAppBar(title: 'Cupões e promoções'),
      body: storeId == null
          ? _NoStore(onCreate: () => context.push('/seller/onboarding'))
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: RizzColors.ink,
                    borderRadius: BorderRadius.circular(RizzRadii.panel),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$active ${active == 1 ? 'promoção ativa' : 'promoções ativas'}',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          color: RizzColors.canvas,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Cria códigos para a tua loja. Os compradores aplicam-nos no carrinho.',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11.5,
                          height: 1.5,
                          color: RizzColors.canvas.withValues(alpha: 0.68),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                RizzButton(
                  label: 'Criar promoção',
                  icon: Icons.add_rounded,
                  onPressed: () => _create(context, ref, storeId),
                  height: 50,
                  fontSize: 13.5,
                ),
                const SizedBox(height: 22),
                const Text(
                  'AS TUAS CAMPANHAS',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.8,
                    color: RizzColors.mutedLight,
                  ),
                ),
                const SizedBox(height: 10),
                if (mine.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: RizzColors.surface,
                      borderRadius: BorderRadius.circular(RizzRadii.card),
                      border: Border.all(color: RizzColors.line),
                    ),
                    child: const Text(
                      'Ainda não tens campanhas. Começa com uma percentagem simples — por exemplo 10% numa primeira compra.',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12,
                        height: 1.55,
                        color: RizzColors.muted,
                      ),
                    ),
                  )
                else
                  for (final promotion in mine) ...[
                    _PromoCard(
                      promotion: promotion,
                      onToggle: () => ref
                          .read(sellerPromotionsProvider.notifier)
                          .toggle(promotion.id),
                      onRemove: () {
                        ref
                            .read(sellerPromotionsProvider.notifier)
                            .remove(promotion.id);
                        showRizzSnackBar(
                          context,
                          'Promoção ${promotion.code} removida.',
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                const SizedBox(height: 10),
                const Text(
                  'Pausar uma promoção mantém o código guardado, mas deixa de funcionar no checkout até voltares a ativá-lo.',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11,
                    height: 1.55,
                    color: RizzColors.muted,
                  ),
                ),
              ],
            ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  const _PromoCard({
    required this.promotion,
    required this.onToggle,
    required this.onRemove,
  });

  final SellerPromotion promotion;
  final VoidCallback onToggle;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(RizzRadii.card),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 10, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        promotion.code,
                        style: TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: promotion.active
                              ? RizzColors.ink
                              : RizzColors.muted,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        promotion.description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: promotion.active,
                  activeThumbColor: RizzColors.canvas,
                  activeTrackColor: RizzColors.ink,
                  onChanged: (_) => onToggle(),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    promotion.active ? 'Ativa no checkout' : 'Pausada',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                      color: promotion.active
                          ? RizzColors.green
                          : RizzColors.muted,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: onRemove,
                  style: TextButton.styleFrom(
                    foregroundColor: RizzColors.danger,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Remover',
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

class _PromoDraft {
  const _PromoDraft({
    required this.code,
    required this.description,
    required this.type,
    required this.value,
    required this.minSubtotal,
  });

  final String code;
  final String description;
  final CouponType type;
  final int value;
  final int minSubtotal;
}

class _PromoSheet extends ConsumerStatefulWidget {
  const _PromoSheet();

  @override
  ConsumerState<_PromoSheet> createState() => _PromoSheetState();
}

class _PromoSheetState extends ConsumerState<_PromoSheet> {
  final _code = TextEditingController();
  final _value = TextEditingController();
  final _min = TextEditingController();
  CouponType _type = CouponType.percent;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _value.dispose();
    _min.dispose();
    super.dispose();
  }

  int? _number(TextEditingController controller) {
    final digits = controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return int.tryParse(digits);
  }

  String get _description => switch (_type) {
    CouponType.percent => '${_number(_value) ?? 0}% de desconto',
    CouponType.fixed => '${formatKz(_number(_value) ?? 0)} de desconto',
    CouponType.freeShipping => 'Entrega gratuita',
  };

  void _submit() {
    final code = _code.text.trim().toUpperCase();
    if (code.length < 3) {
      setState(() => _error = 'O código precisa de pelo menos 3 caracteres.');
      return;
    }
    if (ref.read(sellerPromotionsProvider.notifier).codeTaken(code)) {
      setState(() => _error = 'Esse código já está em uso.');
      return;
    }
    var value = 0;
    if (_type != CouponType.freeShipping) {
      final parsed = _number(_value);
      if (parsed == null || parsed <= 0) {
        setState(() => _error = 'Indica o valor do desconto.');
        return;
      }
      if (_type == CouponType.percent && parsed > 90) {
        setState(() => _error = 'A percentagem máxima é 90%.');
        return;
      }
      value = parsed;
    }
    Navigator.of(context).pop(
      _PromoDraft(
        code: code,
        description: _description,
        type: _type,
        value: value,
        minSubtotal: _number(_min) ?? 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final needsValue = _type != CouponType.freeShipping;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHeader(
              title: 'Nova promoção',
              subtitle: 'O código fica válido no carrinho assim que guardares.',
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _code,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                LengthLimitingTextInputFormatter(16),
              ],
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
              decoration: InputDecoration(
                labelText: 'Código',
                hintText: 'Ex.: KOTA10',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'TIPO DE DESCONTO',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
                color: RizzColors.muted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in CouponType.values)
                  ChoiceChip(
                    label: Text(switch (type) {
                      CouponType.percent => 'Percentagem',
                      CouponType.fixed => 'Valor fixo',
                      CouponType.freeShipping => 'Entrega grátis',
                    }),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            if (needsValue) ...[
              const SizedBox(height: 16),
              TextField(
                controller: _value,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Valor',
                  suffixText: _type == CouponType.percent ? '%' : 'Kz',
                ),
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _min,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Compra mínima (opcional)',
                suffixText: 'Kz',
              ),
            ),
            const SizedBox(height: 18),
            RizzButton(label: 'Criar promoção', onPressed: _submit),
          ],
        ),
      ),
    );
  }
}

class _NoStore extends StatelessWidget {
  const _NoStore({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Sem loja ativa',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Cria a tua loja para começares a criar campanhas.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: RizzColors.muted),
          ),
          const SizedBox(height: 22),
          RizzButton(label: 'Criar a minha loja', onPressed: onCreate),
        ],
      ),
    );
  }
}
