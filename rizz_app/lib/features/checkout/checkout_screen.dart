import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/legal_sheet.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/address.dart';
import '../../data/models/cart.dart';
import '../../data/models/order.dart';
import '../../state/auth.dart';
import '../../state/providers.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  PaymentMethod _payment = PaymentMethod.multicaixaExpress;
  String? _addressId;
  bool _processing = false;
  bool _express = false;
  bool _acceptedTerms = false;

  int get _expressFee => _express ? 3500 : 0;

  Future<void> _pickAddress(List<Address> addresses) async {
    final selected = await showRizzSheet<String>(
      context,
      _AddressPickerSheet(
        addresses: addresses,
        selectedId:
            _addressId ??
            (addresses.isEmpty
                ? null
                : addresses
                      .firstWhere(
                        (address) => address.isDefault,
                        orElse: () => addresses.first,
                      )
                      .id),
      ),
    );
    if (selected == null || !mounted) return;
    if (selected == 'manage') {
      await context.push('/addresses');
      return;
    }
    setState(() => _addressId = selected);
  }

  Future<void> _pay() async {
    final cart = ref.read(cartProvider);
    final addresses = ref.read(addressesProvider);
    if (cart.isEmpty) {
      showRizzSnackBar(context, 'O carrinho está vazio.', error: true);
      return;
    }
    final ownStoreId = ref.read(authProvider).session?.storeId;
    if (ownStoreId != null &&
        cart.lines.any((line) => line.storeId == ownStoreId)) {
      showRizzSnackBar(
        context,
        'Não podes comprar da tua própria loja. Remove esses artigos.',
        error: true,
      );
      return;
    }
    if (addresses.isEmpty) {
      showRizzSnackBar(
        context,
        'Adiciona um endereço de entrega primeiro.',
        error: true,
      );
      await context.push('/addresses');
      return;
    }
    final address = addresses.firstWhere(
      (item) => item.id == _addressId,
      orElse: () => addresses.firstWhere(
        (item) => item.isDefault,
        orElse: () => addresses.first,
      ),
    );

    if (!_acceptedTerms) {
      showRizzSnackBar(
        context,
        'Aceita os Termos e a Privacidade para continuares.',
        error: true,
      );
      return;
    }

    setState(() => _processing = true);
    HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final result = ref
        .read(checkoutProvider)
        .placeOrder(
          cart: cart,
          address: address,
          paymentMethod: _payment,
          expressFee: _expressFee,
        );

    if (!mounted) return;
    setState(() => _processing = false);

    if (!result.ok) {
      showRizzSnackBar(context, result.error!, error: true);
      return;
    }

    context.pushReplacement('/order-success/${result.order!.id}');
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final addresses = ref.watch(addressesProvider);
    final ownStoreId = ref.watch(authProvider).session?.storeId;
    final ownLines = ownStoreId == null
        ? const <CartLine>[]
        : cart.lines.where((line) => line.storeId == ownStoreId).toList();
    final blockedByOwnStore = ownLines.isNotEmpty;
    final selectedAddress = addresses.isEmpty
        ? null
        : addresses.firstWhere(
            (address) => address.id == _addressId,
            orElse: () => addresses.firstWhere(
              (address) => address.isDefault,
              orElse: () => addresses.first,
            ),
          );

    if (cart.isEmpty) {
      return Scaffold(
        appBar: const RizzAppBar(title: 'Finalizar compra'),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'O teu carrinho está vazio.',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 220,
                child: RizzButton(
                  label: 'Explorar produtos',
                  onPressed: () => context.go('/explore'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: const RizzAppBar(title: 'Finalizar compra'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const _CheckoutSteps(),
          const SizedBox(height: 18),
          _SectionLabel('Entregar em'),
          const SizedBox(height: 10),
          _AddressCard(
            address: selectedAddress,
            onTap: () => _pickAddress(addresses),
          ),
          if (blockedByOwnStore) ...[
            const SizedBox(height: 12),
            _OwnStoreWarning(
              count: ownLines.length,
              onRemove: () {
                for (final line in ownLines) {
                  ref.read(cartProvider.notifier).remove(line);
                }
              },
            ),
          ],
          const SizedBox(height: 22),
          _SectionLabel('Entrega'),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _DeliveryOptionCard(
                  label: 'Padrão',
                  eta: '1–3 dias',
                  price: cart.deliveryTotal == 0
                      ? 'Grátis'
                      : formatKz(cart.deliveryTotal),
                  selected: !_express,
                  onTap: () => setState(() => _express = false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _DeliveryOptionCard(
                  label: 'Expresso',
                  eta: 'Hoje',
                  price: '+${formatKz(3500)}',
                  selected: _express,
                  onTap: () => setState(() => _express = true),
                  highlight: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _SectionLabel('Pagamento'),
          const SizedBox(height: 10),
          for (final method in PaymentMethod.values) ...[
            _PaymentCard(
              method: method,
              selected: _payment == method,
              onTap: () => setState(() => _payment = method),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 2),
          _PaymentNote(
            method: _payment,
            phone: ref.watch(profileProvider).phone,
            balance: ref.watch(profileProvider).balance,
          ),
          const SizedBox(height: 18),
          _TermsRow(
            accepted: _acceptedTerms,
            onChanged: (value) => setState(() => _acceptedTerms = value),
          ),
          const SizedBox(height: 20),
          _SectionLabel('Resumo do pedido'),
          const SizedBox(height: 10),
          _OrderSummary(
            cart: cart,
            delivery: cart.deliveryTotal + _expressFee,
            total: cart.total + _expressFee,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 14,
                color: RizzColors.green,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Os teus dados de pagamento estão protegidos.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: RizzColors.green),
                ),
              ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: RizzColors.surface,
          border: Border(top: BorderSide(color: RizzColors.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total a pagar',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: RizzColors.muted,
                      ),
                    ),
                    Text(
                      formatKz(cart.total + _expressFee),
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
                    label: blockedByOwnStore
                        ? 'Remove os teus artigos'
                        : _processing
                        ? 'A processar...'
                        : 'Pagar ${formatKz(cart.total + _expressFee)}',
                    icon: _processing ? null : Icons.lock_outline_rounded,
                    loading: _processing,
                    onPressed: (_processing || blockedByOwnStore) ? null : _pay,
                    height: 50,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OwnStoreWarning extends StatelessWidget {
  const _OwnStoreWarning({required this.count, required this.onRemove});

  final int count;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
      decoration: BoxDecoration(
        color: RizzColors.dangerSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RizzColors.danger.withValues(alpha: 0.28)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.storefront_outlined,
            size: 19,
            color: RizzColors.danger,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Estás a comprar da tua própria loja',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: RizzColors.danger,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  count == 1
                      ? 'Remove o artigo para continuares.'
                      : 'Remove os $count artigos para continuares.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: RizzColors.danger, fontSize: 10.5),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: onRemove,
            style: TextButton.styleFrom(
              foregroundColor: RizzColors.danger,
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: 10),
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
    );
  }
}

class _CheckoutSteps extends StatelessWidget {
  const _CheckoutSteps();

  @override
  Widget build(BuildContext context) {
    const steps = ['Entrega', 'Pagamento', 'Revisão'];
    return Row(
      children: [
        for (var index = 0; index < steps.length; index++) ...[
          _Step(index: index, label: steps[index], active: index == 0),
          if (index < steps.length - 1)
            Expanded(
              child: Container(
                height: 1,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                color: RizzColors.line,
              ),
            ),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.label, required this.active});

  final int index;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? RizzColors.ink : RizzColors.sand,
            shape: BoxShape.circle,
          ),
          child: Text(
            '${index + 1}',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: active ? RizzColors.canvas : RizzColors.muted,
            ),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 10.5,
            fontWeight: FontWeight.w800,
            color: active ? RizzColors.ink : RizzColors.muted,
          ),
        ),
      ],
    );
  }
}

class _DeliveryOptionCard extends StatelessWidget {
  const _DeliveryOptionCard({
    required this.label,
    required this.eta,
    required this.price,
    required this.selected,
    required this.onTap,
    this.highlight = false,
  });

  final String label;
  final String eta;
  final String price;
  final bool selected;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RizzColors.card,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? RizzColors.ink : RizzColors.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: RizzColors.ink,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: highlight ? RizzColors.sand : RizzColors.ink,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      eta,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        color: highlight ? RizzColors.ink : RizzColors.canvas,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                price,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: RizzColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TermsRow extends StatelessWidget {
  const _TermsRow({required this.accepted, required this.onChanged});

  final bool accepted;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Checkbox(
            value: accepted,
            onChanged: (value) => onChanged(value ?? false),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Aceito os ',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: RizzColors.muted,
                  ),
                ),
                _InlineLink(
                  label: 'Termos',
                  onTap: () => showLegalSheet(
                    context,
                    title: 'Termos de utilização',
                    intro: 'Resumo simples das regras que aplicamos a compras e vendas na RIZZ.',
                    points: const [
                      'Uma conta por número de telefone. A mesma conta compra e vende.',
                      'Os preços são em kwanzas (Kz) e a entrega é calculada por loja.',
                      'Podes devolver um artigo até 14 dias depois da entrega.',
                      'O saldo RIZZ só é debitado quando confirmas a compra.',
                    ],
                  ),
                ),
                const Text(
                  ' e a ',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: RizzColors.muted,
                  ),
                ),
                _InlineLink(
                  label: 'Privacidade',
                  onTap: () => showLegalSheet(
                    context,
                    title: 'Política de privacidade',
                    intro: 'Guardamos o mínimo necessário para a tua conta, entregas e suporte.',
                    points: const [
                      'O teu número serve para entregas e contacto com a loja.',
                      'Moradas e encomendas ficam ligadas apenas à tua conta.',
                      'Não vendemos dados pessoais a terceiros.',
                      'Podes pedir a eliminação da conta e dos dados a qualquer momento.',
                    ],
                  ),
                ),
                const Text(
                  '.',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: RizzColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InlineLink extends StatelessWidget {
  const _InlineLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          color: RizzColors.ink,
          decoration: TextDecoration.underline,
          decorationColor: RizzColors.line,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label, style: Theme.of(context).textTheme.titleLarge);
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.address, required this.onTap});

  final Address? address;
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
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RizzColors.line),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: address == null
                    ? const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Adicionar endereço',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Precisas de um endereço para receber o pedido.',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: RizzColors.muted,
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                address!.label,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(width: 6),
                              if (address!.isDefault)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: RizzColors.greenSoft,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: const Text(
                                    'Padrão',
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w800,
                                      color: RizzColors.green,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            address!.fullLine,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            address!.cityLine,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            address!.phone,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
              ),
              TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 30),
                ),
                child: const Text('Alterar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? RizzColors.canvas : RizzColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? RizzColors.ink : RizzColors.line,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? RizzColors.ink : RizzColors.line,
                    width: 1.5,
                  ),
                  color: selected ? RizzColors.ink : Colors.transparent,
                ),
                child: selected
                    ? const Icon(
                        Icons.circle,
                        size: 8,
                        color: RizzColors.canvas,
                      )
                    : null,
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            method.label,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        if (method == PaymentMethod.multicaixaExpress) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: RizzColors.sand,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'RECOMENDADO',
                              style: TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 7,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: RizzColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      method.description,
                      style: Theme.of(context).textTheme.bodySmall,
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

class _PaymentNote extends StatelessWidget {
  const _PaymentNote({
    required this.method,
    required this.phone,
    required this.balance,
  });

  final PaymentMethod method;
  final String phone;
  final int balance;

  @override
  Widget build(BuildContext context) {
    final message = switch (method) {
      PaymentMethod.multicaixaExpress =>
        'Vais receber um pedido de pagamento no número $phone. Autoriza na app Multicaixa Express.',
      PaymentMethod.reference => 'Depois de confirmares, recebes uma referência para pagar em qualquer ATM ou homebanking.',
      PaymentMethod.cash => 'Prepara o valor exato. O estafeta confirma o pagamento no momento da entrega.',
      PaymentMethod.wallet =>
        'Saldo RIZZ disponível: ${formatKz(balance)}. O valor é debitado na hora e fica registado na tua carteira.',
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RizzColors.canvas,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 15,
            color: RizzColors.muted,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({
    required this.cart,
    required this.delivery,
    required this.total,
  });

  final CartState cart;
  final int delivery;
  final int total;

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
        children: [
          _SummaryRow(
            label:
                '${cart.itemCount} ${cart.itemCount == 1 ? 'artigo' : 'artigos'} · '
                '${cart.storeCount} ${cart.storeCount == 1 ? 'loja' : 'lojas'}',
            value: formatKz(cart.subtotal),
          ),
          if (cart.discount > 0) ...[
            const SizedBox(height: 9),
            _SummaryRow(
              label: 'Desconto ${cart.couponCode ?? ''}',
              value: '-${formatKz(cart.discount)}',
              highlight: true,
            ),
          ],
          const SizedBox(height: 9),
          _SummaryRow(
            label: 'Entrega',
            value: delivery == 0 ? 'Grátis' : formatKz(delivery),
            highlight: delivery == 0,
          ),
          const Divider(height: 24),
          Row(
            children: [
              Text('Total', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              Text(
                formatKz(total),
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

class _AddressPickerSheet extends StatelessWidget {
  const _AddressPickerSheet({
    required this.addresses,
    required this.selectedId,
  });

  final List<Address> addresses;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SheetHeader(
          title: 'Escolhe o endereço',
          subtitle: 'Onde queres receber esta encomenda?',
        ),
        for (final address in addresses)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: Icon(
              address.id == selectedId
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: address.id == selectedId
                  ? RizzColors.ink
                  : RizzColors.mutedLight,
              size: 20,
            ),
            title: Text(
              address.label,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
            subtitle: Text(
              '${address.fullLine}\n${address.cityLine}',
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 11,
                height: 1.35,
                color: RizzColors.muted,
              ),
            ),
            isThreeLine: true,
            onTap: () => Navigator.of(context).pop(address.id),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: RizzButton(
            label: 'Gerir endereços',
            icon: Icons.add_location_alt_outlined,
            variant: RizzButtonVariant.secondary,
            onPressed: () => Navigator.of(context).pop('manage'),
          ),
        ),
      ],
    );
  }
}
