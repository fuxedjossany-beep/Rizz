import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/product_card.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_chip.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/store.dart';
import '../../data/seed_data.dart';
import '../../state/providers.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({
    super.key,
    this.initialCategory = 'todos',
    this.initialSort = 'relevance',
    this.autofocus = false,
  });

  final String initialCategory;
  final String initialSort;
  final bool autofocus;

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  late final TextEditingController _searchController;
  late final FocusNode _searchFocus;
  late String _category;
  late String _sort;
  String _storeId = 'todos';
  double _maxPrice = 900000;

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _sort = widget.initialSort;
    _searchController = TextEditingController();
    _searchFocus = FocusNode();
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  int get _activeFilterCount {
    var count = 0;
    if (_category != 'todos') count++;
    if (_storeId != 'todos') count++;
    if (_maxPrice < 900000) count++;
    return count;
  }

  void _clearFilters() {
    setState(() {
      _category = 'todos';
      _storeId = 'todos';
      _maxPrice = 900000;
      _sort = 'relevance';
    });
  }

  Future<void> _openFilters(List<Store> stores) async {
    final result = await showRizzSheet<_FilterResult>(
      context,
      _FilterSheet(
        category: _category,
        storeId: _storeId,
        sort: _sort,
        maxPrice: _maxPrice,
        stores: stores,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      _category = result.category;
      _storeId = result.storeId;
      _sort = result.sort;
      _maxPrice = result.maxPrice;
    });
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(catalogProvider);
    final query = _searchController.text;
    final results = catalog.search(
      query,
      category: _category,
      storeId: _storeId,
      maxPrice: _maxPrice.round(),
      sort: _sort,
    );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Explorar',
                            style: Theme.of(context).textTheme.headlineLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${catalog.products.length} peças escolhidas para ti.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    RizzIconButton(
                      icon: Icons.tune_rounded,
                      badge: _activeFilterCount > 0,
                      onTap: () => _openFilters(catalog.stores),
                      tooltip: 'Filtros',
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Sapatilhas, headphones, relógios...',
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      size: 20,
                      color: RizzColors.muted,
                    ),
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                  ),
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
                    itemCount: kCategories.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = kCategories[index];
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
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${results.length} ${results.length == 1 ? 'resultado' : 'resultados'}',
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: RizzColors.muted,
                        ),
                      ),
                    ),
                    if (_activeFilterCount > 0)
                      GestureDetector(
                        onTap: _clearFilters,
                        child: const Padding(
                          padding: EdgeInsets.only(right: 10),
                          child: Text(
                            'Limpar',
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: RizzColors.ink,
                            ),
                          ),
                        ),
                      ),
                    PopupMenuButton<String>(
                      initialValue: _sort,
                      onSelected: (value) => setState(() => _sort = value),
                      color: RizzColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      itemBuilder: (context) => const [
                        PopupMenuItem(
                          value: 'relevance',
                          child: Text('Relevância'),
                        ),
                        PopupMenuItem(
                          value: 'newest',
                          child: Text('Novidades'),
                        ),
                        PopupMenuItem(
                          value: 'price-asc',
                          child: Text('Preço: menor primeiro'),
                        ),
                        PopupMenuItem(
                          value: 'price-desc',
                          child: Text('Preço: maior primeiro'),
                        ),
                        PopupMenuItem(
                          value: 'rating',
                          child: Text('Melhor avaliados'),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: RizzColors.card,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: RizzColors.line),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.swap_vert_rounded,
                              size: 15,
                              color: RizzColors.ink,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _sortLabel(_sort),
                              style: const TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: RizzColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (results.isEmpty)
              SliverToBoxAdapter(
                child: EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'Nada por aqui... ainda',
                  message: 'Não encontrámos nada com esses filtros. Tenta outra pesquisa ou limpa os filtros.',
                  actionLabel: 'Limpar filtros',
                  onAction: _clearFilters,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => ProductCard(
                      product: results[index],
                      showStore: true,
                      imagePadding: 12,
                    ),
                    childCount: results.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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

  String _sortLabel(String sort) => switch (sort) {
    'newest' => 'Novidades',
    'price-asc' => 'Menor preço',
    'price-desc' => 'Maior preço',
    'rating' => 'Avaliação',
    _ => 'Relevância',
  };
}

class _FilterResult {
  const _FilterResult({
    required this.category,
    required this.storeId,
    required this.sort,
    required this.maxPrice,
  });

  final String category;
  final String storeId;
  final String sort;
  final double maxPrice;
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet({
    required this.category,
    required this.storeId,
    required this.sort,
    required this.maxPrice,
    required this.stores,
  });

  final String category;
  final String storeId;
  final String sort;
  final double maxPrice;
  final List<Store> stores;

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  late String _category;
  late String _storeId;
  late String _sort;
  late double _maxPrice;

  @override
  void initState() {
    super.initState();
    _category = widget.category;
    _storeId = widget.storeId;
    _sort = widget.sort;
    _maxPrice = widget.maxPrice;
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.55,
      maxChildSize: 0.94,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            const SheetHeader(
              title: 'Filtros',
              subtitle: 'Refina a tua pesquisa.',
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                children: [
                  const _FilterLabel('Categoria'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final category in kCategories)
                        RizzChip(
                          label: category.label,
                          selected: _category == category.id,
                          onTap: () => setState(() => _category = category.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _FilterLabel('Preço máximo'),
                  Row(
                    children: [
                      Text(
                        '0 Kz',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const Spacer(),
                      Text(
                        _maxPrice >= 900000
                            ? '900 mil Kz ou mais'
                            : 'Até ${(_maxPrice / 1000).round()} mil Kz',
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: RizzColors.ink,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: _maxPrice,
                    min: 0,
                    max: 900000,
                    divisions: 18,
                    activeColor: RizzColors.ink,
                    inactiveColor: RizzColors.sand,
                    onChanged: (value) {
                      setState(() {
                        _maxPrice = value < 5000 ? 5000 : value;
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  const _FilterLabel('Loja'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      RizzChip(
                        label: 'Todas',
                        selected: _storeId == 'todos',
                        onTap: () => setState(() => _storeId = 'todos'),
                      ),
                      for (final store in widget.stores)
                        RizzChip(
                          label: store.name,
                          selected: _storeId == store.id,
                          onTap: () => setState(() => _storeId = store.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const _FilterLabel('Ordenar por'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in const {
                        'relevance': 'Relevância',
                        'newest': 'Novidades',
                        'price-asc': 'Menor preço',
                        'price-desc': 'Maior preço',
                        'rating': 'Avaliação',
                      }.entries)
                        RizzChip(
                          label: entry.value,
                          selected: _sort == entry.key,
                          onTap: () => setState(() => _sort = entry.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  RizzButton(
                    label: 'Aplicar filtros',
                    icon: Icons.check_rounded,
                    onPressed: () => Navigator.of(context).pop(
                      _FilterResult(
                        category: _category,
                        storeId: _storeId,
                        sort: _sort,
                        maxPrice: _maxPrice,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(
                      const _FilterResult(
                        category: 'todos',
                        storeId: 'todos',
                        sort: 'relevance',
                        maxPrice: 900000,
                      ),
                    ),
                    child: const Text('Limpar tudo'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterLabel extends StatelessWidget {
  const _FilterLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: RizzColors.muted,
        ),
      ),
    );
  }
}
