import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/product.dart';
import '../../state/auth.dart';
import '../../state/providers.dart';
import '../../state/seller_providers.dart';
import 'seller_widgets.dart';

enum _StockFilter { all, active, soldOut, paused }

extension on _StockFilter {
  String get label => switch (this) {
    _StockFilter.all => 'Todos os produtos',
    _StockFilter.active => 'Ativos',
    _StockFilter.soldOut => 'Esgotados',
    _StockFilter.paused => 'Pausados',
  };

  bool matches(Product product) => switch (this) {
    _StockFilter.all => true,
    _StockFilter.active => product.active,
    _StockFilter.soldOut => product.soldOut,
    _StockFilter.paused => product.paused,
  };
}

class SellerProductsScreen extends ConsumerStatefulWidget {
  const SellerProductsScreen({super.key});

  @override
  ConsumerState<SellerProductsScreen> createState() =>
      _SellerProductsScreenState();
}

class _SellerProductsScreenState extends ConsumerState<SellerProductsScreen> {
  final _search = TextEditingController();
  String _query = '';
  int _visible = 5;
  _StockFilter _filter = _StockFilter.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Product> _filtered(List<Product> products) {
    final query = _query.trim().toLowerCase();
    return products
        .where((product) => _filter.matches(product))
        .where(
          (product) =>
              query.isEmpty ||
              product.name.toLowerCase().contains(query) ||
              product.brand.toLowerCase().contains(query),
        )
        .toList();
  }

  void _onSearch(String value) {
    setState(() {
      _query = value;
      _visible = 5;
    });
  }

  Future<void> _pickFilter(List<Product> products) async {
    final selected = await showRizzSheet<_StockFilter>(
      context,
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHeader(title: 'Filtrar produtos'),
            for (final filter in _StockFilter.values)
              _FilterOption(
                label: filter.label,
                count: products.where(filter.matches).length,
                selected: filter == _filter,
                onTap: () => Navigator.of(context).pop(filter),
              ),
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      setState(() {
        _filter = selected;
        _visible = 5;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = ref.watch(authProvider).session;
    final storeName = session?.storeName ?? 'A minha loja';
    final products = ref.watch(sellerProductsProvider);
    final filtered = _filtered(products);
    final shown = filtered.take(_visible).toList();
    final active = products.where((p) => p.active).length;
    final soldOut = products.where((p) => p.soldOut).length;
    final paused = products.where((p) => p.paused).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/seller/products/new'),
        backgroundColor: RizzColors.ink,
        foregroundColor: RizzColors.canvas,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        tooltip: 'Novo produto',
        child: const Icon(Icons.add_rounded, size: 26),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 96),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Produtos', style: theme.textTheme.headlineLarge),
                      const SizedBox(height: 2),
                      Text(
                        '${products.length} produtos · $storeName',
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: RizzColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                SellerAccountButton(name: storeName, size: 44),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 7,
              runSpacing: 6,
              children: [
                _SummaryBadge(
                  label: '$active ativos',
                  color: RizzColors.green,
                  background: RizzColors.greenSoft,
                ),
                _SummaryBadge(
                  label: '$soldOut esgotados',
                  color: RizzColors.danger,
                  background: RizzColors.dangerSoft,
                ),
                _SummaryBadge(
                  label: '$paused pausado',
                  color: RizzColors.ink,
                  background: RizzColors.sand,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: TextField(
                      controller: _search,
                      onChanged: _onSearch,
                      textInputAction: TextInputAction.search,
                      textAlignVertical: TextAlignVertical.center,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Pesquisar produtos…',
                        hintStyle: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: RizzColors.mutedLight,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 19,
                          color: RizzColors.muted,
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 42,
                          minHeight: 0,
                        ),
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                onPressed: () {
                                  _search.clear();
                                  _onSearch('');
                                },
                                icon: const Icon(Icons.close_rounded, size: 17),
                                tooltip: 'Limpar',
                              ),
                        suffixIconConstraints: const BoxConstraints(
                          minWidth: 38,
                          minHeight: 0,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: RizzColors.ink,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _pickFilter(products),
                    child: SizedBox(
                      width: 46,
                      height: 46,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Icon(
                            Icons.tune_rounded,
                            size: 19,
                            color: RizzColors.canvas,
                          ),
                          if (_filter != _StockFilter.all)
                            Positioned(
                              top: 11,
                              right: 11,
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: RizzColors.canvas,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              _EmptyProducts(
                query: _query,
                filtered: _filter != _StockFilter.all,
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: RizzColors.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: RizzColors.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var index = 0; index < shown.length; index++) ...[
                      if (index > 0)
                        const Divider(height: 1, color: RizzColors.line),
                      _ProductRow(product: shown[index]),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'A mostrar ${shown.length} de ${filtered.length} produtos',
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: RizzColors.mutedLight,
                    ),
                  ),
                ),
                if (_visible < filtered.length)
                  TextButton.icon(
                    onPressed: () => setState(() => _visible += 5),
                    icon: const Icon(Icons.expand_more_rounded, size: 16),
                    label: const Text('Ver mais produtos'),
                    style: TextButton.styleFrom(
                      foregroundColor: RizzColors.ink,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryBadge extends StatelessWidget {
  const _SummaryBadge({
    required this.label,
    required this.color,
    required this.background,
  });

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Manrope',
              fontSize: 9,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterOption extends StatelessWidget {
  const _FilterOption({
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
    return Material(
      color: selected ? RizzColors.canvas : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: RizzColors.ink,
                  ),
                ),
              ),
              Text(
                '$count',
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: RizzColors.muted,
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 18,
                color: selected ? RizzColors.ink : RizzColors.mutedLight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductRow extends ConsumerWidget {
  const _ProductRow({required this.product});

  final Product product;

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final updated = await showRizzSheet<Product>(
      context,
      _EditProductSheet(product: product),
    );
    if (updated == null || !context.mounted) return;
    ref.read(catalogProductsProvider.notifier).update(updated);
    showRizzSnackBar(context, 'Produto atualizado na loja.');
  }

  Future<void> _restock(BuildContext context, WidgetRef ref) async {
    final stock = await showRizzSheet<int>(
      context,
      _RestockSheet(product: product),
    );
    if (stock == null || !context.mounted) return;
    ref.read(catalogProductsProvider.notifier).setStock(product.id, stock);
    showRizzSnackBar(context, 'Stock de "${product.name}" atualizado.');
  }

  void _togglePause(BuildContext context, WidgetRef ref) {
    final pause = !product.paused;
    ref.read(catalogProductsProvider.notifier).setPaused(product.id, pause);
    showRizzSnackBar(
      context,
      pause
          ? '"${product.name}" pausado e escondido da loja.'
          : '"${product.name}" ativo na loja.',
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Apagar produto?'),
        content: Text(
          '"${product.name}" deixa de estar disponível na loja e no '
          'catálogo. Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Apagar',
              style: TextStyle(color: RizzColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    ref.read(catalogProductsProvider.notifier).remove(product.id);
    showRizzSnackBar(context, '"${product.name}" apagado.');
  }

  void _handleAction(BuildContext context, WidgetRef ref, String action) {
    switch (action) {
      case 'edit':
        _edit(context, ref);
      case 'restock':
        _restock(context, ref);
      case 'activate':
      case 'pause':
        _togglePause(context, ref);
      case 'delete':
        _delete(context, ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final soldOut = product.soldOut;
    final paused = product.paused;
    final variant = [
      if (product.colors.isNotEmpty) product.colors.first.name,
      if (product.brand.isNotEmpty) product.brand,
    ].join(' · ');
    final statusColor = soldOut
        ? RizzColors.danger
        : paused
        ? RizzColors.ink
        : RizzColors.green;
    final statusBackground = soldOut
        ? RizzColors.dangerSoft
        : paused
        ? RizzColors.sand
        : RizzColors.greenSoft;

    return Material(
      color: soldOut
          ? RizzColors.dangerSoft.withValues(alpha: 0.35)
          : Colors.transparent,
      child: InkWell(
        onTap: () => _edit(context, ref),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 6, 11),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: RizzColors.imageBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: RizzImage(
                  product.image,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                  errorIconSize: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: RizzColors.ink,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      variant.isEmpty ? product.category : variant,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                        color: RizzColors.muted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusBackground,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            product.statusLabel.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 7,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.3,
                              color: statusColor,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            formatKz(product.price),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: RizzColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    soldOut
                        ? 'Repor'
                        : paused
                        ? 'Ativar'
                        : 'Stock',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 9,
                      fontWeight: soldOut || paused
                          ? FontWeight.w800
                          : FontWeight.w500,
                      color: soldOut
                          ? RizzColors.danger
                          : paused
                          ? RizzColors.ink
                          : RizzColors.muted,
                    ),
                  ),
                  Text(
                    '${product.stock}',
                    style: TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      color: soldOut ? RizzColors.danger : RizzColors.ink,
                    ),
                  ),
                  SizedBox(
                    width: 28,
                    height: 22,
                    child: PopupMenuButton<String>(
                      tooltip: 'Opções do produto',
                      padding: EdgeInsets.zero,
                      iconSize: 18,
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: RizzColors.mutedLight,
                      ),
                      onSelected: (action) =>
                          _handleAction(context, ref, action),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Editar'),
                        ),
                        if (soldOut)
                          const PopupMenuItem(
                            value: 'restock',
                            child: Text('Repor stock'),
                          )
                        else if (paused)
                          const PopupMenuItem(
                            value: 'activate',
                            child: Text('Ativar'),
                          )
                        else
                          const PopupMenuItem(
                            value: 'pause',
                            child: Text('Pausar'),
                          ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Apagar'),
                        ),
                      ],
                    ),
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

class _EmptyProducts extends StatelessWidget {
  const _EmptyProducts({required this.query, required this.filtered});

  final String query;
  final bool filtered;

  @override
  Widget build(BuildContext context) {
    final label = query.trim().isNotEmpty
        ? 'Nenhum produto para "$query".'
        : filtered
        ? 'Não há produtos com este estado.'
        : 'Ainda não tens produtos.';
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
            Icons.search_off_rounded,
            size: 30,
            color: RizzColors.mutedLight,
          ),
          const SizedBox(height: 10),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _EditProductSheet extends StatefulWidget {
  const _EditProductSheet({required this.product});

  final Product product;

  @override
  State<_EditProductSheet> createState() => _EditProductSheetState();
}

class _EditProductSheetState extends State<_EditProductSheet> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _description;
  late String _category;

  static const _categories = {
    'tenis': 'Tênis',
    'moda': 'Moda',
    'tecnologia': 'Tecnologia',
    'casa': 'Casa',
    'acessorios': 'Acessórios',
  };

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.product.name);
    _price = TextEditingController(text: '${widget.product.price}');
    _stock = TextEditingController(text: '${widget.product.stock}');
    _description = TextEditingController(text: widget.product.description);
    _category = _categories.containsKey(widget.product.category)
        ? widget.product.category
        : 'moda';
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final price = int.tryParse(_price.text) ?? 0;
    final stock = int.tryParse(_stock.text) ?? 0;
    if (name.isEmpty || price <= 0 || stock < 0) {
      showRizzSnackBar(context, 'Preenche nome, preço e stock válidos.');
      return;
    }
    Navigator.of(context).pop(
      widget.product.copyWith(
        name: name,
        price: price,
        stock: stock,
        category: _category,
        description: _description.text.trim(),
        isNew: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHeader(
                title: 'Editar produto',
                subtitle: 'As alterações aparecem de imediato na loja pública.',
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Nome'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _price,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Preço Kz'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _stock,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Stock'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(labelText: 'Categoria'),
                items: [
                  for (final entry in _categories.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Text(entry.value),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _description,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: 'Descrição'),
              ),
              const SizedBox(height: 18),
              RizzButton(
                label: 'Guardar alterações',
                icon: Icons.check_rounded,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestockSheet extends StatefulWidget {
  const _RestockSheet({required this.product});

  final Product product;

  @override
  State<_RestockSheet> createState() => _RestockSheetState();
}

class _RestockSheetState extends State<_RestockSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.product.stock}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(
              title: 'Repor stock',
              subtitle: '"${widget.product.name}" na loja.',
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Unidades disponíveis',
                prefixIcon: Icon(Icons.inventory_2_outlined, size: 18),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final amount in [0, 5, 10, 25, 50])
                  ActionChip(
                    label: Text('$amount'),
                    onPressed: () => _controller.text = '$amount',
                  ),
              ],
            ),
            const SizedBox(height: 18),
            RizzButton(
              label: 'Atualizar stock',
              icon: Icons.check_rounded,
              onPressed: () {
                final stock = int.tryParse(_controller.text);
                if (stock == null) {
                  showRizzSnackBar(context, 'Escreve um número válido.');
                  return;
                }
                Navigator.of(context).pop(stock);
              },
            ),
          ],
        ),
      ),
    );
  }
}
