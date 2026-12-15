import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/empty_state.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/rizz_chip.dart';
import '../../data/seed_data.dart';
import '../../state/providers.dart';

class FavoritesScreen extends ConsumerStatefulWidget {
  const FavoritesScreen({super.key});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  String _category = 'todos';

  @override
  Widget build(BuildContext context) {
    final favorites = ref.watch(favoritesProvider);
    final catalog = ref.watch(catalogProvider);
    final products = catalog.products
        .where((product) => favorites.contains(product.id))
        .toList();
    final categories = <String>{
      for (final product in products) product.category,
    };
    final visible = _category == 'todos'
        ? products
        : products.where((product) => product.category == _category).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: products.isEmpty
            ? Column(
                children: [
                  const _FavoritesHeader(count: 0),
                  Expanded(
                    child: EmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: 'Ainda sem favoritos',
                      message: 'Toca no coração de qualquer peça para a guardares aqui. A tua seleção fica sempre à mão.',
                      actionLabel: 'Explorar produtos',
                      onAction: () => context.go('/explore'),
                    ),
                  ),
                ],
              )
            : CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _FavoritesHeader(count: products.length),
                  ),
                  if (categories.length > 1)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: SizedBox(
                          height: 40,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            children: [
                              RizzChip(
                                label: 'Tudo',
                                selected: _category == 'todos',
                                onTap: () =>
                                    setState(() => _category = 'todos'),
                              ),
                              for (final category in categories) ...[
                                const SizedBox(width: 8),
                                RizzChip(
                                  label: categoryLabel(category),
                                  selected: _category == category,
                                  onTap: () =>
                                      setState(() => _category = category),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => ProductCard(
                          product: visible[index],
                          showStore: true,
                          imagePadding: 12,
                        ),
                        childCount: visible.length,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 22,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.58,
                          ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _FavoritesHeader extends StatelessWidget {
  const _FavoritesHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Favoritos', style: Theme.of(context).textTheme.headlineLarge),
          const SizedBox(height: 2),
          Text(
            count == 0
                ? 'As peças que guardares aparecem aqui.'
                : '$count ${count == 1 ? 'peça guardada' : 'peças guardadas'} para ti.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
