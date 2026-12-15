import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../state/providers.dart';

class StoreScreen extends ConsumerStatefulWidget {
  const StoreScreen({super.key, required this.storeId});

  final String storeId;

  @override
  ConsumerState<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends ConsumerState<StoreScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && _tab != _tabController.index) {
        setState(() => _tab = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final store = catalog.storeOrNull(widget.storeId);
    if (store == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Loja')),
        body: EmptyState(
          icon: Icons.storefront_outlined,
          title: 'Loja indisponível',
          message: 'Esta loja já não está no RIZZ.',
          actionLabel: 'Voltar',
          onAction: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      );
    }
    final following = ref.watch(followedStoresProvider).contains(store.id);
    final products = catalog.byStore(store.id);
    final newProducts = products.where((product) => product.isNew).toList();

    return Scaffold(
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 210,
            pinned: true,
            backgroundColor: RizzColors.canvas,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            leadingWidth: 60,
            leading: Padding(
              padding: const EdgeInsets.only(left: 12),
              child: Center(
                child: RizzIconButton(
                  icon: Icons.arrow_back_rounded,
                  size: 38,
                  iconSize: 18,
                  onTap: () =>
                      context.canPop() ? context.pop() : context.go('/'),
                  tooltip: 'Voltar',
                ),
              ),
            ),
            actions: [
              RizzIconButton(
                icon: Icons.ios_share_rounded,
                size: 38,
                iconSize: 17,
                onTap: () {
                  Clipboard.setData(
                    ClipboardData(text: 'https://rizz.ao/store/${store.id}'),
                  );
                  showRizzSnackBar(context, 'Link da loja copiado.');
                },
                tooltip: 'Partilhar',
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  RizzImage(
                    store.coverAsset,
                    fit: BoxFit.cover,
                    errorColor: colorFromHex(store.colorHex),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0x660C1310),
                          Color(0x110C1310),
                          Color(0xCC0C1310),
                        ],
                        stops: [0, 0.45, 1],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 16,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        StoreAvatar(
                          initials: store.initials,
                          color: colorFromHex(store.colorHex),
                          size: 58,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      store.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'Sora',
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.8,
                                        color: RizzColors.canvas,
                                      ),
                                    ),
                                  ),
                                  if (store.verified) ...[
                                    const SizedBox(width: 5),
                                    const Icon(
                                      Icons.verified_rounded,
                                      size: 15,
                                      color: RizzColors.canvas,
                                    ),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                store.handle,
                                style: const TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: RizzColors.canvas,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          store.bio,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 106,
                        child: RizzButton(
                          label: following ? 'A seguir' : 'Seguir',
                          onPressed: () {
                            final nowFollowing = ref
                                .read(followedStoresProvider.notifier)
                                .toggle(store.id);
                            showRizzSnackBar(
                              context,
                              nowFollowing
                                  ? 'Estás a seguir ${store.name}.'
                                  : 'Deixaste de seguir ${store.name}.',
                            );
                          },
                          variant: following
                              ? RizzButtonVariant.secondary
                              : RizzButtonVariant.dark,
                          height: 42,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: RizzColors.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: RizzColors.line),
                    ),
                    child: Row(
                      children: [
                        _Stat(
                          value: store.rating.toStringAsFixed(1),
                          label: 'Avaliação',
                        ),
                        _StatDivider(),
                        _Stat(
                          value: _followers(store.followers),
                          label: 'Seguidores',
                        ),
                        _StatDivider(),
                        _Stat(value: '${products.length}', label: 'Produtos'),
                        _StatDivider(),
                        _Stat(
                          value: formatKz(store.deliveryFee),
                          label: 'Entrega',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        store.location,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _TabsDelegate(
              TabBar(
                controller: _tabController,
                indicatorColor: RizzColors.ink,
                indicatorSize: TabBarIndicatorSize.label,
                indicatorWeight: 2.5,
                labelColor: RizzColors.ink,
                unselectedLabelColor: RizzColors.muted,
                labelStyle: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
                dividerColor: RizzColors.line,
                tabs: [
                  Tab(text: 'Produtos (${products.length})'),
                  Tab(text: 'Novidades (${newProducts.length})'),
                  const Tab(text: 'Sobre'),
                ],
              ),
            ),
          ),
          if (_tab == 2)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sobre a loja',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${store.bio} A ${store.name} faz parte da curadoria RIZZ, '
                      'com peças selecionadas e envios acompanhados do início ao fim.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 20),
                    const _AboutTile(
                      title: 'Entregas',
                      body: 'Entregamos em Luanda em 1 a 3 dias úteis. Compras acima de 150 000 Kz têm entrega grátis.',
                    ),
                    const _AboutTile(
                      title: 'Devoluções',
                      body: 'Tens 14 dias para devolver qualquer peça, sem custos, desde que esteja no estado original.',
                    ),
                    const _AboutTile(
                      title: 'Pagamentos',
                      body: 'Multicaixa Express, referência Multicaixa ou pagamento na entrega.',
                    ),
                    const _AboutTile(
                      title: 'Apoio ao cliente',
                      body: 'Fala connosco pelo chat RIZZ, todos os dias, das 8h às 20h.',
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              sliver: (_tab == 0 ? products : newProducts).isEmpty
                  ? SliverToBoxAdapter(
                      child: EmptyState(
                        compact: true,
                        icon: Icons.auto_awesome_outlined,
                        title: 'Sem novidades por agora',
                        message: 'Esta loja ainda não publicou novidades. Vê todos os produtos.',
                        actionLabel: 'Ver produtos',
                        onAction: () => _tabController.animateTo(0),
                      ),
                    )
                  : SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final list = _tab == 0 ? products : newProducts;
                          return ProductCard(
                            product: list[index],
                            imagePadding: 12,
                          );
                        },
                        childCount: (_tab == 0 ? products : newProducts).length,
                      ),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 22,
                            crossAxisSpacing: 14,
                            childAspectRatio: 0.61,
                          ),
                    ),
            ),
        ],
      ),
    );
  }

  String _followers(int value) {
    if (value >= 1000) {
      final formatted = value / 1000;
      return '${formatted.toStringAsFixed(formatted % 1 == 0 ? 0 : 1)} mil';
    }
    return '$value';
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: RizzColors.ink,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            maxLines: 1,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 8.5,
              fontWeight: FontWeight.w500,
              color: RizzColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 30, color: RizzColors.line);
  }
}

class _TabsDelegate extends SliverPersistentHeaderDelegate {
  _TabsDelegate(this.tabBar);

  final TabBar tabBar;

  @override
  double get minExtent => tabBar.preferredSize.height + 8;

  @override
  double get maxExtent => tabBar.preferredSize.height + 8;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: RizzColors.canvas,
      padding: const EdgeInsets.only(top: 8),
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabsDelegate oldDelegate) => false;
}

class _AboutTile extends StatelessWidget {
  const _AboutTile({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RizzColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 3),
          Text(body, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
