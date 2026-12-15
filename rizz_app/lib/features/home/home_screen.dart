import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_chip.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/store_card.dart';
import '../../data/seed_data.dart';
import '../../state/providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String _category = 'tenis';
  String _location = 'Luanda, Talatona';

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
  }

  void _chooseLocation() {
    showRizzSheet<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(
            title: 'Onde queres receber?',
            subtitle: 'Escolhe a tua zona para veres entregas disponíveis.',
          ),
          for (final location in const [
            'Luanda, Talatona',
            'Luanda, Ingombota',
            'Luanda, Maianga',
            'Luanda, Kilamba',
          ])
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20),
              leading: Icon(
                _location == location
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: _location == location
                    ? RizzColors.ink
                    : RizzColors.mutedLight,
                size: 20,
              ),
              title: Text(
                location,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () {
                setState(() => _location = location);
                Navigator.of(context).pop();
              },
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final profile = ref.watch(profileProvider);
    final unread = ref
        .watch(notificationsProvider)
        .where((n) => !n.read)
        .length;

    final featured = _category == 'todos'
        ? catalog.featured
        : catalog
              .byCategory(_category)
              .where((product) => product.featured)
              .toList();
    final curated = featured.isEmpty
        ? catalog.byCategory(_category).take(6).toList()
        : featured;
    final arrivals =
        (catalog.newArrivals.isNotEmpty
                ? catalog.newArrivals
                : catalog.featured)
            .take(4)
            .toList();

    return Scaffold(
      body: RefreshIndicator(
        color: RizzColors.ink,
        backgroundColor: RizzColors.card,
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Material(
                            color: RizzColors.card,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                              side: const BorderSide(color: RizzColors.line),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: _chooseLocation,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(11, 9, 9, 9),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.location_on_rounded,
                                      size: 15,
                                      color: RizzColors.ink,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        _location.replaceFirst('Luanda, ', ''),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Manrope',
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: RizzColors.ink,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.keyboard_arrow_down_rounded,
                                      size: 16,
                                      color: RizzColors.muted,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RizzIconButton(
                        icon: Icons.notifications_none_rounded,
                        size: 40,
                        iconSize: 19,
                        badge: unread > 0,
                        onTap: () => context.push('/notifications'),
                        tooltip: 'Notificações',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${greeting()}, ${profile.firstName}.',
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: RizzColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'O que procuras hoje?',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Material(
                        color: RizzColors.card,
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.push('/explore?focus=1'),
                          child: Container(
                            height: 52,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              border: Border.all(color: RizzColors.line),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.search_rounded,
                                  size: 20,
                                  color: RizzColors.muted,
                                ),
                                const SizedBox(width: 10),
                                const Expanded(
                                  child: Text(
                                    'Sapatilhas, headphones…',
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: RizzColors.mutedLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Material(
                      color: RizzColors.ink,
                      borderRadius: BorderRadius.circular(16),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => context.push('/explore'),
                        child: const SizedBox(
                          width: 52,
                          height: 52,
                          child: Icon(
                            Icons.tune_rounded,
                            size: 21,
                            color: RizzColors.canvas,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 14),
                child: SizedBox(
                  height: 40,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: kCategories.length - 1,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = kCategories[index + 1];
                      return RizzChip(
                        label: category.label,
                        selected: _category == category.id,
                        onTap: () => setState(() => _category = category.id),
                      );
                    },
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: _HeroBanner(
                  onTap: () => context.push('/product/sneaker-urban-01'),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                child: SectionHeader(
                  title: 'Escolhidos para ti',
                  actionLabel: 'Ver tudo',
                  onAction: () => context.push('/explore'),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 262,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: curated.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final product = curated[index];
                    return ProductCard(
                      product: product,
                      width: 168,
                      imagePadding: 10,
                    );
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 26, 20, 14),
                child: SectionHeader(
                  title: 'Novidades',
                  subtitle: 'Acabaram de chegar ao RIZZ.',
                  actionLabel: 'Ver tudo',
                  onAction: () => context.push('/explore?sort=newest'),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) =>
                      ProductCard(product: arrivals[index], imagePadding: 14),
                  childCount: arrivals.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.63,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                child: SectionHeader(
                  title: 'Lojas em destaque',
                  subtitle: 'Curadoria de quem percebe.',
                  actionLabel: 'Explorar',
                  onAction: () => context.push('/explore'),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 148,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: catalog.featuredStores.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) =>
                      StoreCard(store: catalog.featuredStores[index]),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: RizzColors.card,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: RizzColors.line),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: RizzColors.ink,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_shipping_outlined,
                          size: 19,
                          color: RizzColors.canvas,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Entrega em Luanda',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Grátis em compras acima de 150 000 Kz.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 17,
                        color: RizzColors.muted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: Material(
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        color: RizzColors.green,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF1B5B44), RizzColors.ink],
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -20,
                bottom: -16,
                child: Transform.rotate(
                  angle: -0.22,
                  child: RizzImage(
                    'assets/images/products/sneaker-urban-01-1.webp',
                    width: 200,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 148, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'FEITO EM ANGOLA',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                        color: Color(0xFFD8D1C2),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'A rua veste\nRIZZ.',
                      style: TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        height: 1.02,
                        letterSpacing: -1.1,
                        color: RizzColors.canvas,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Nova coleção · Verão 2026',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFD8D1C2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.fromLTRB(11, 7, 8, 7),
                      decoration: BoxDecoration(
                        color: RizzColors.canvas,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Ver coleção',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              color: RizzColors.ink,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 14,
                            color: RizzColors.ink,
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
    );
  }
}
