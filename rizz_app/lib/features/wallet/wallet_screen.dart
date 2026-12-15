import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_chip.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/activity.dart';
import '../../state/providers.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  String _filter = 'todas';

  Future<void> _topUp() async {
    final amount = await showRizzSheet<int>(context, const _TopUpSheet());
    if (amount == null || amount <= 0 || !mounted) return;
    final now = DateTime.now();
    ref.read(profileProvider.notifier).topUp(amount);
    ref
        .read(walletProvider.notifier)
        .addTransaction(
          WalletTransaction(
            id: 'tx-${now.millisecondsSinceEpoch}',
            title: 'Carregamento',
            subtitle: 'Multicaixa Express',
            amount: amount,
            date: now,
            type: WalletTransactionType.topup,
          ),
        );
    HapticFeedback.mediumImpact();
    showRizzSnackBar(
      context,
      '${formatKz(amount)} adicionados à tua carteira.',
    );
  }

  void _howItWorks() {
    showRizzSheet<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(
            title: 'Como funciona a carteira',
            subtitle: 'O teu saldo RIZZ, sempre pronto a usar.',
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              children: [
                _InfoRow(
                  title: 'Carrega quando quiseres',
                  body: 'Usa Multicaixa Express ou referência para adicionar saldo. O valor fica disponível na hora.',
                ),
                _InfoRow(
                  title: 'Paga em segundos',
                  body: 'No checkout, escolhe a carteira RIZZ e confirma com um toque. Sem números de cartão.',
                ),
                _InfoRow(
                  title: 'Ganha cashback',
                  body: 'Recebes até 5% de volta em compras selecionadas. O cashback entra automaticamente.',
                ),
                _InfoRow(
                  title: 'Seguro por design',
                  body: 'O teu saldo está protegido. Podes consultar todas as movimentações a qualquer momento.',
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: RizzButton(
              label: 'Entendi',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final transactions = ref.watch(walletProvider);
    final filtered = switch (_filter) {
      'entradas' => transactions.where((item) => item.isCredit).toList(),
      'saidas' => transactions.where((item) => !item.isCredit).toList(),
      _ => transactions,
    };
    final totalIn = transactions
        .where((item) => item.isCredit)
        .fold(0, (sum, item) => sum + item.amount);
    final totalOut = transactions
        .where((item) => !item.isCredit)
        .fold(0, (sum, item) => sum + item.amount.abs());

    return Scaffold(
      appBar: RizzAppBar(
        title: 'Carteira RIZZ',
        actions: [
          RizzIconButton(
            icon: Icons.info_outline_rounded,
            size: 38,
            iconSize: 18,
            onTap: _howItWorks,
            tooltip: 'Como funciona',
          ),
        ],
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: RizzColors.ink,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Saldo para compras',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: RizzColors.canvas.withValues(alpha: 0.65),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${profile.points} pts',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: RizzColors.canvas.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  formatKz(profile.balance),
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.6,
                    height: 1,
                    color: RizzColors.canvas,
                  ),
                ),
                const SizedBox(height: 18),
                RizzButton(
                  label: 'Carregar saldo',
                  icon: Icons.add_rounded,
                  onPressed: _topUp,
                  variant: RizzButtonVariant.secondary,
                  height: 46,
                  fontSize: 13,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Entradas',
                  value: formatKz(totalIn),
                  color: RizzColors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MiniStat(
                  label: 'Saídas',
                  value: formatKz(totalOut),
                  color: RizzColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('Movimentos', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              Text(
                '${transactions.length} no total',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                RizzChip(
                  label: 'Todas',
                  selected: _filter == 'todas',
                  onTap: () => setState(() => _filter = 'todas'),
                ),
                const SizedBox(width: 8),
                RizzChip(
                  label: 'Entradas',
                  selected: _filter == 'entradas',
                  onTap: () => setState(() => _filter = 'entradas'),
                ),
                const SizedBox(width: 8),
                RizzChip(
                  label: 'Saídas',
                  selected: _filter == 'saidas',
                  onTap: () => setState(() => _filter = 'saidas'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const EmptyState(
              compact: true,
              icon: Icons.swap_vert_rounded,
              title: 'Sem movimentos',
              message: 'Ainda não há movimentos neste filtro.',
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: RizzColors.card,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: RizzColors.line),
              ),
              child: Column(
                children: [
                  for (var index = 0; index < filtered.length; index++) ...[
                    if (index > 0) const Divider(height: 1),
                    _TransactionRow(transaction: filtered[index]),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({required this.transaction});

  final WalletTransaction transaction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 1),
                Text(
                  '${transaction.subtitle} · ${relativeTime(transaction.date)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${transaction.isCredit ? '+' : '−'}${formatKz(transaction.amount.abs())}',
            style: TextStyle(
              fontFamily: 'Sora',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: transaction.isCredit ? RizzColors.green : RizzColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 2),
          Text(body, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _TopUpSheet extends StatefulWidget {
  const _TopUpSheet();

  @override
  State<_TopUpSheet> createState() => _TopUpSheetState();
}

class _TopUpSheetState extends State<_TopUpSheet> {
  final TextEditingController _controller = TextEditingController();
  int _selected = 25000;

  static const _amounts = [10000, 25000, 50000, 100000];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int? get _amount {
    final typed = int.tryParse(
      _controller.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    return typed != null && typed > 0 ? typed : _selected;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(
            title: 'Carregar saldo',
            subtitle: 'Escolhe o valor a adicionar à tua carteira.',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final amount in _amounts)
                      RizzChip(
                        label: formatKz(amount),
                        selected:
                            _selected == amount &&
                            _controller.text.trim().isEmpty,
                        onTap: () => setState(() {
                          _selected = amount;
                          _controller.clear();
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Outro valor',
                    hintText: 'Ex.: 30 000',
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: RizzColors.canvas,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pagamento via Multicaixa Express',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: RizzColors.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Confirmas o pagamento no telemóvel antes de concluir.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                RizzButton(
                  label: _amount == null
                      ? 'Escolhe um valor'
                      : 'Carregar ${formatKz(_amount!)}',
                  icon: Icons.add_card_rounded,
                  onPressed: _amount == null
                      ? null
                      : () => Navigator.of(context).pop(_amount),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
