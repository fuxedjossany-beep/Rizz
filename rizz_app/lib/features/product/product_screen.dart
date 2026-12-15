import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_chip.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../core/widgets/section_header.dart';
import '../../data/models/product.dart';
import '../../data/models/store.dart';
import '../../state/providers.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key, required this.productId});

  final String productId;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  final PageController _pageController = PageController();
  final GlobalKey _sizeKey = GlobalKey();
  int _page = 0;
  String? _selectedColor;
  String? _selectedSize;
  bool _sizeError = false;
  bool _expanded = false;
  bool _added = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _share(Product product) {
    Clipboard.setData(
      ClipboardData(text: 'https://rizz.ao/product/${product.id}'),
    );
    showRizzSnackBar(context, 'Link do produto copiado.');
  }

  void _addToCart(Product product, Store store) {
    if (product.paused) {
      showRizzSnackBar(
        context,
        'Este produto está pausado pela loja.',
        error: true,
      );
      return;
    }
    if (product.stock <= 0) {
      showRizzSnackBar(context, 'Este produto está esgotado.', error: true);
      return;
    }
    if (product.hasSizes && _selectedSize == null) {
      setState(() => _sizeError = true);
      showRizzSnackBar(context, 'Escolhe o teu tamanho primeiro.', error: true);
      final sizeContext = _sizeKey.currentContext;
      if (sizeContext != null) {
        Scrollable.ensureVisible(
          sizeContext,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          alignment: 0.2,
        );
      }
      return;
    }
    ref
        .read(cartProvider.notifier)
        .add(
          product,
          store,
          size: _selectedSize ?? '',
          color:
              _selectedColor ??
              (product.colors.isEmpty ? '' : product.colors.first.name),
        );
    HapticFeedback.mediumImpact();
    setState(() => _added = true);
    showRizzSnackBar(
      context,
      '${product.name} adicionado ao carrinho.',
      actionLabel: 'Ver carrinho',
      onAction: () => context.go('/cart'),
    );
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _added = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final product = catalog.productById(widget.productId);
    if (product == null) {
      return Scaffold(
        appBar: const RizzAppBar(title: 'Produto'),
        body: EmptyState(
          icon: Icons.inventory_2_outlined,
          title: 'Produto indisponível',
          message: 'Este produto já não está no catálogo RIZZ.',
          actionLabel: 'Voltar',
          onAction: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      );
    }
    final store = catalog.storeById(product.storeId);
    final related = catalog.relatedTo(product);
    final selectedColorName =
        _selectedColor ??
        (product.colors.isEmpty ? null : product.colors.first.name);
    final colorName = selectedColorName;

    return Scaffold(
      appBar: RizzAppBar(
        title: 'Produto',
        actions: [
          RizzIconButton(
            icon: Icons.ios_share_rounded,
            size: 38,
            iconSize: 17,
            onTap: () => _share(product),
            tooltip: 'Partilhar',
          ),
          const SizedBox(width: 8),
          FavoriteButton(
            productId: product.id,
            size: 38,
            onImage: false,
            announce: true,
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        color: RizzColors.imageBg,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        children: [
                          PageView.builder(
                            controller: _pageController,
                            itemCount: product.images.length,
                            onPageChanged: (page) =>
                                setState(() => _page = page),
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: const EdgeInsets.all(22),
                                child: RizzImage(
                                  product.images[index],
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                  errorIconSize: 28,
                                ),
                              );
                            },
                          ),
                          if (product.hasDiscount)
                            Positioned(
                              top: 12,
                              left: 12,
                              child: RizzBadge(
                                label: '-${product.discountPercent}%',
                                background: RizzColors.ink,
                                foreground: RizzColors.canvas,
                              ),
                            ),
                          if (product.images.length > 1)
                            Positioned(
                              left: 0,
                              right: 0,
                              bottom: 14,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (
                                    var index = 0;
                                    index < product.images.length;
                                    index++
                                  )
                                    AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      width: _page == index ? 18 : 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: _page == index
                                            ? RizzColors.ink
                                            : RizzColors.ink.withValues(
                                                alpha: 0.22,
                                              ),
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      product.brand.toUpperCase(),
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                        color: RizzColors.muted,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatKz(product.price),
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              height: 1.1,
                              color: RizzColors.ink,
                            ),
                          ),
                          if (product.hasDiscount) ...[
                            const SizedBox(height: 2),
                            Text(
                              formatKz(product.compareAtPrice),
                              style: const TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: RizzColors.mutedLight,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ],
                          const SizedBox(height: 2),
                          Text(
                            formatInstallments(product.price),
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: RizzColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _Stars(rating: product.rating),
                      const SizedBox(width: 6),
                      Text(
                        '${product.rating.toStringAsFixed(1)} · ${product.reviewCount} avaliações',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 18),
                  if (product.colors.isNotEmpty) ...[
                    Row(
                      children: [
                        Text(
                          'Cor: ${colorName ?? ''}',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const Spacer(),
                        Text(
                          '${product.colors.length} ${product.colors.length == 1 ? 'opção' : 'opções'}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      children: [
                        for (final color in product.colors)
                          _ColorSwatch(
                            color: color,
                            selected: _selectedColor == color.name,
                            onTap: () =>
                                setState(() => _selectedColor = color.name),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                  ],
                  if (product.hasSizes) ...[
                    Container(
                      key: _sizeKey,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: RizzColors.card,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: _sizeError
                              ? RizzColors.danger
                              : RizzColors.line,
                          width: _sizeError ? 1.4 : 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Text(
                                'Escolhe o teu tamanho',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const Spacer(),
                              TextButton(
                                onPressed: () => _showSizeGuide(store),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: const Size(0, 28),
                                  foregroundColor: RizzColors.muted,
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Guia de tamanhos',
                                      style: TextStyle(
                                        fontFamily: 'Manrope',
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Icon(Icons.north_east_rounded, size: 12),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final size in product.sizes)
                                _SizeChip(
                                  size: size,
                                  selected: _selectedSize == size,
                                  onTap: () => setState(() {
                                    _selectedSize = size;
                                    _sizeError = false;
                                  }),
                                ),
                            ],
                          ),
                          if (_sizeError) ...[
                            const SizedBox(height: 8),
                            const Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Seleciona um tamanho para continuar.',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: RizzColors.danger,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: RizzColors.card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: RizzColors.line),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.local_shipping_outlined,
                          size: 20,
                          color: RizzColors.green,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Entrega em Luanda',
                                style: TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: RizzColors.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${_deliveryRange(store)} · ${formatKz(store.deliveryFee)} · Devolução grátis em 14 dias',
                                style: const TextStyle(
                                  fontFamily: 'Manrope',
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w500,
                                  height: 1.3,
                                  color: RizzColors.muted,
                                ),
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
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: product.paused || product.stock <= 0
                          ? RizzColors.dangerSoft
                          : product.stock <= 3
                          ? RizzColors.sand
                          : RizzColors.greenSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          product.paused
                              ? Icons.pause_circle_outline_rounded
                              : product.stock <= 0
                              ? Icons.remove_shopping_cart_outlined
                              : Icons.inventory_2_outlined,
                          size: 17,
                          color: product.paused || product.stock <= 0
                              ? RizzColors.danger
                              : product.stock <= 3
                              ? RizzColors.ink
                              : RizzColors.green,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            product.paused
                                ? 'Pausado pela loja — indisponível de momento.'
                                : product.stock <= 0
                                ? 'Esgotado — volta mais tarde ou segue a loja.'
                                : product.stock <= 3
                                ? 'Últimas ${product.stock} ${product.stock == 1 ? 'unidade' : 'unidades'} em stock.'
                                : 'Em stock · ${product.stock} unidades disponíveis.',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: product.paused || product.stock <= 0
                                  ? RizzColors.danger
                                  : product.stock <= 3
                                  ? RizzColors.ink
                                  : RizzColors.green,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Sobre esta peça',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: 8),
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 240),
                    crossFadeState: _expanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    firstChild: Text(
                      product.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    secondChild: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.description,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 12),
                        for (final detail in product.details)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 7),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(
                                  padding: EdgeInsets.only(top: 2),
                                  child: Icon(
                                    Icons.check_circle_rounded,
                                    size: 15,
                                    color: RizzColors.green,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    detail,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _expanded = !_expanded),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                    ),
                    child: Text(_expanded ? 'Ler menos' : 'Ler mais'),
                  ),
                  const SizedBox(height: 14),
                  Material(
                    color: RizzColors.card,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => context.push('/store/${store.id}'),
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            StoreAvatar(
                              initials: store.initials,
                              color: colorFromHex(store.colorHex),
                              size: 38,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Vendido por',
                                    style: TextStyle(
                                      fontFamily: 'Manrope',
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: RizzColors.muted,
                                    ),
                                  ),
                                  Text(
                                    store.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall,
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
                  const SizedBox(height: 4),
                ],
              ),
            ),
          ),
          if (related.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: SectionHeader(
                  title: 'Também vais gostar',
                  actionLabel: 'Ver tudo',
                  onAction: () => context.push('/explore'),
                ),
              ),
            ),
          if (related.isNotEmpty)
            SliverToBoxAdapter(
              child: SizedBox(
                height: 258,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: related.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 14),
                  itemBuilder: (context, index) => ProductCard(
                    product: related[index],
                    width: 158,
                    imagePadding: 10,
                  ),
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 110)),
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
                      'Total',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: RizzColors.muted,
                      ),
                    ),
                    Text(
                      formatKz(product.price),
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                        color: RizzColors.ink,
                        height: 1.1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: RizzButton(
                    label: _added
                        ? 'Adicionado'
                        : product.paused
                        ? 'Produto pausado'
                        : product.stock <= 0
                        ? 'Esgotado'
                        : product.hasSizes && _selectedSize == null
                        ? 'Escolhe o tamanho'
                        : 'Adicionar ao carrinho',
                    icon: _added
                        ? Icons.check_rounded
                        : Icons.shopping_bag_outlined,
                    onPressed: product.paused || product.stock <= 0
                        ? null
                        : () => _addToCart(product, store),
                    height: 50,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _deliveryRange(Store store) {
    if (store.id == 'miuu') return '2–3 dias úteis';
    return '1–3 dias úteis';
  }

  void _showSizeGuide(Store store) {
    showRizzSheet<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHeader(
            title: 'Guia de tamanhos',
            subtitle: 'Mede o pé e compara com a tabela.',
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(
              children: [
                for (final row in const [
                  ('38', '24,0 cm'),
                  ('39', '24,7 cm'),
                  ('40', '25,3 cm'),
                  ('41', '26,0 cm'),
                  ('42', '26,7 cm'),
                  ('43', '27,3 cm'),
                  ('44', '28,0 cm'),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 44,
                          child: Text(
                            'Tamanho ${row.$1}',
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: RizzColors.ink,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Comprimento do pé ${row.$2}',
                          style: const TextStyle(
                            fontFamily: 'Manrope',
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: RizzColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Entre dois tamanhos? Escolhe o maior para mais conforto.',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: RizzColors.muted,
                  ),
                ),
                const SizedBox(height: 16),
                RizzButton(
                  label: 'Entendi',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 0; index < 5; index++)
          Icon(
            rating >= index + 0.75
                ? Icons.star_rounded
                : rating >= index + 0.25
                ? Icons.star_half_rounded
                : Icons.star_border_rounded,
            size: 15,
            color: RizzColors.orangeDark,
          ),
      ],
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final ProductColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: 'Cor ${color.name}',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 38,
          height: 38,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: selected ? RizzColors.ink : RizzColors.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorFromHex(color.hex),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
            ),
          ),
        ),
      ),
    );
  }
}

class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.size,
    required this.selected,
    required this.onTap,
  });

  final String size;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? RizzColors.ink : RizzColors.canvas,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: selected ? RizzColors.ink : RizzColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 40,
          child: Center(
            child: Text(
              size,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: selected ? RizzColors.canvas : RizzColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
