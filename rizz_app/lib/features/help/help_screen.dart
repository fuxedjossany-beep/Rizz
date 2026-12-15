import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/order.dart';
import '../../state/providers.dart';

class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';

  static const _faqs = <({String question, String answer})>[
    (
      question: 'Quanto tempo demora a entrega?',
      answer: 'Entregamos em Luanda entre 1 e 3 dias úteis. Assim que a encomenda sair da loja, recebes uma notificação com a previsão de entrega.',
    ),
    (
      question: 'Posso devolver um artigo?',
      answer: 'Sim. Tens 14 dias após a entrega para devolver qualquer peça, sem custos, desde que esteja no estado original e com a embalagem. Pede a devolução em "As minhas encomendas".',
    ),
    (
      question: 'Que métodos de pagamento aceitam?',
      answer: 'Aceitamos Multicaixa Express, referência Multicaixa e pagamento na entrega. Também podes usar o saldo da tua carteira RIZZ.',
    ),
    (
      question: 'Como funciona o saldo RIZZ?',
      answer: 'Podes carregar saldo na carteira e usá-lo para pagar encomendas em segundos. Recebes ainda cashback em compras selecionadas.',
    ),
    (
      question: 'Os cupões são acumuláveis?',
      answer: 'Não. Cada encomenda pode usar um cupão de cada vez, e o cupão tem de cumprir o valor mínimo indicado.',
    ),
    (
      question: 'Como sigo uma loja?',
      answer: 'Na página da loja, toca em "Seguir". Passas a receber novidades e lançamentos dessa loja nas notificações.',
    ),
    (
      question: 'A entrega é gratuita?',
      answer: 'A entrega é gratuita em compras acima de 150 000 Kz e nas lojas com entrega gratuita. Também podes usar o cupão FRETEGRATIS.',
    ),
    (
      question: 'Posso alterar o endereço depois de comprar?',
      answer: 'Enquanto a encomenda estiver em processamento, fala connosco pelo chat e ajudamos a alterar o endereço. Depois de sair para entrega já não é possível.',
    ),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<({String question, String answer})> get _filtered {
    if (_query.trim().isEmpty) return _faqs;
    final query = _query.toLowerCase();
    return _faqs
        .where(
          (faq) =>
              faq.question.toLowerCase().contains(query) ||
              faq.answer.toLowerCase().contains(query),
        )
        .toList();
  }

  void _contact(String channel) {
    showRizzSheet<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: channel,
            subtitle: 'A nossa equipa responde em minutos.',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: RizzColors.canvas,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.schedule_rounded,
                        size: 17,
                        color: RizzColors.ink,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          'Todos os dias, das 8h às 20h.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                RizzButton(
                  label: 'Iniciar conversa',
                  icon: Icons.chat_bubble_outline_rounded,
                  onPressed: () {
                    Navigator.of(context).pop();
                    showRizzSnackBar(
                      context,
                      'Pedido de apoio enviado. Falamos contigo em breve.',
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(ordersProvider);
    final faqs = _filtered;

    return Scaffold(
      appBar: const RizzAppBar(title: 'Ajuda'),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: RizzColors.ink,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: RizzColors.canvas.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.support_agent_rounded,
                    size: 21,
                    color: RizzColors.canvas,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Como podemos ajudar?',
                  style: TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                    color: RizzColors.canvas,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Procura uma resposta rápida ou fala com a nossa equipa.',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: RizzColors.canvas.withValues(alpha: 0.68),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _search,
                  onChanged: (value) => setState(() => _query = value),
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Pesquisa uma dúvida...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: RizzColors.muted,
                    ),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _search.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded, size: 16),
                          ),
                    fillColor: RizzColors.canvas,
                    isDense: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _ContactCard(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: 'Chat',
                  subtitle: 'Resposta imediata',
                  onTap: () => _contact('Chat RIZZ'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ContactCard(
                  icon: Icons.mail_outline_rounded,
                  title: 'E-mail',
                  subtitle: 'apoio@rizz.ao',
                  onTap: () => _contact('E-mail de apoio'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ContactCard(
                  icon: Icons.phone_outlined,
                  title: 'Telefone',
                  subtitle: '+244 923 000 000',
                  onTap: () => _contact('Telefone de apoio'),
                ),
              ),
            ],
          ),
          if (orders.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Ajuda com uma encomenda',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            Container(
              decoration: BoxDecoration(
                color: RizzColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: RizzColors.line),
              ),
              child: Column(
                children: [
                  for (
                    var index = 0;
                    index < orders.take(3).length;
                    index++
                  ) ...[
                    if (index > 0) const Divider(height: 1, indent: 14),
                    InkWell(
                      onTap: () => context.push('/orders/${orders[index].id}'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    orders[index].number,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    '${formatDateShort(orders[index].createdAt)} · ${orders[index].status.shortLabel}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              size: 18,
                              color: RizzColors.mutedLight,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          Text(
            'Perguntas frequentes',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          if (faqs.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: RizzColors.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: RizzColors.line),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 28,
                    color: RizzColors.muted,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Não encontrámos essa dúvida.',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tenta outra palavra ou fala com a nossa equipa.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            )
          else
            for (final faq in faqs) ...[
              _FaqTile(question: faq.question, answer: faq.answer),
              const SizedBox(height: 8),
            ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RizzColors.greenSoft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 18,
                  color: RizzColors.green,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Compra protegida',
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: RizzColors.green,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Se algo correr mal, devolvemos o teu dinheiro. É a garantia RIZZ.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: RizzColors.green),
                      ),
                    ],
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

class _ContactCard extends StatelessWidget {
  const _ContactCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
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
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RizzColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 19, color: RizzColors.ink),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: RizzColors.ink,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontSize: 9.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.question, required this.answer});

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RizzColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          iconColor: RizzColors.ink,
          collapsedIconColor: RizzColors.muted,
          title: Text(
            question,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: RizzColors.ink,
            ),
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                answer,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontSize: 11.5, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
