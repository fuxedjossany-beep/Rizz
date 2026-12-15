import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../data/seller_data.dart';
import '../../state/auth.dart';
import '../../state/seller_providers.dart';
import 'seller_widgets.dart';

enum _OrderFilter { todos, preparar, caminho }

class SellerOrdersScreen extends ConsumerStatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  ConsumerState<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends ConsumerState<SellerOrdersScreen> {
  final _search = TextEditingController();
  _OrderFilter _filter = _OrderFilter.todos;
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<SellerOrder> _apply(List<SellerOrder> orders) {
    final query = _query.trim().toLowerCase();
    return orders.where((order) {
      final matchesFilter = switch (_filter) {
        _OrderFilter.todos => true,
        _OrderFilter.preparar => order.status.isPreparing,
        _OrderFilter.caminho => order.status == SellerOrderStatus.aCaminho,
      };
      final matchesQuery =
          query.isEmpty ||
          order.number.toLowerCase().contains(query) ||
          order.customerPhone.toLowerCase().contains(query) ||
          order.customerName.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    final orders = ref.watch(sellerOrdersProvider);
    final preparing = orders.where((order) => order.status.isPreparing).length;
    final onTheWay = orders
        .where((order) => order.status == SellerOrderStatus.aCaminho)
        .length;
    final filtered = _apply(orders);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            SellerPageHeading(
              title: 'Pedidos',
              trailing: SellerAccountButton(
                name: session?.storeName ?? 'A minha loja',
                size: 44,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Pesquisar pedidos da loja',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: RizzColors.muted,
                ),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.close_rounded, size: 18),
                        tooltip: 'Limpar',
                      ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _FilterTab(
                  label: 'Todos',
                  count: orders.length,
                  selected: _filter == _OrderFilter.todos,
                  onTap: () => setState(() => _filter = _OrderFilter.todos),
                ),
                const SizedBox(width: 20),
                _FilterTab(
                  label: 'A preparar',
                  count: preparing,
                  selected: _filter == _OrderFilter.preparar,
                  onTap: () => setState(() => _filter = _OrderFilter.preparar),
                ),
                const SizedBox(width: 20),
                _FilterTab(
                  label: 'A caminho',
                  count: onTheWay,
                  selected: _filter == _OrderFilter.caminho,
                  onTap: () => setState(() => _filter = _OrderFilter.caminho),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              formatDateLong(DateTime.now()).toUpperCase(),
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.8,
                color: RizzColors.mutedLight,
              ),
            ),
            const SizedBox(height: 10),
            if (filtered.isEmpty)
              _EmptyOrders(query: _query)
            else
              for (final order in filtered) ...[
                _OrderCard(order: order),
                const SizedBox(height: 8),
              ],
          ],
        ),
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label ($count)',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: selected ? RizzColors.ink : RizzColors.mutedLight,
            ),
          ),
          const SizedBox(height: 5),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: selected ? 26 : 0,
            decoration: BoxDecoration(
              color: RizzColors.ink,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final SellerOrder order;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RizzColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/seller/orders/${order.id}'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.number,
                          style: const TextStyle(
                            fontFamily: 'Sora',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.2,
                            color: RizzColors.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${order.customerName} · ${order.itemLabel}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  SellerStatusChip(order: order),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(color: RizzColors.line, height: 1),
              const SizedBox(height: 8),
              Row(
                children: [
                  Text(
                    formatKz(order.subtotal),
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: RizzColors.ink,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'Ver pedido',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: RizzColors.ink,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: RizzColors.ink,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.receipt_long_outlined,
            size: 30,
            color: RizzColors.mutedLight,
          ),
          const SizedBox(height: 10),
          Text(
            query.isEmpty
                ? 'Sem pedidos neste filtro.'
                : 'Nenhum pedido para "$query".',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
