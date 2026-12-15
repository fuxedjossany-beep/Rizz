import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/photo_picker.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_list_row.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/product.dart';
import '../../state/auth.dart';
import '../../state/providers.dart';

class SellerNewProductScreen extends ConsumerStatefulWidget {
  const SellerNewProductScreen({super.key});

  @override
  ConsumerState<SellerNewProductScreen> createState() =>
      _SellerNewProductScreenState();
}

class _SellerNewProductScreenState
    extends ConsumerState<SellerNewProductScreen> {
  final _name = TextEditingController();
  final _price = TextEditingController();
  final _stock = TextEditingController(text: '24');
  final _description = TextEditingController();
  String _category = 'Moda / Calçado';
  bool _publishing = false;
  String? _nameError;
  String? _priceError;
  String? _photoError;

  /// Real photos picked from the device, stored as data URIs.
  final List<String> _photos = [];

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    if (_photos.length >= 6) {
      showRizzSnackBar(context, 'Limite de 6 fotos atingido.');
      return;
    }
    String? photo;
    try {
      photo = await pickPhotoDataUri();
    } catch (_) {
      if (mounted) {
        showRizzSnackBar(
          context,
          'Não foi possível abrir a galeria. Tenta novamente.',
          error: true,
        );
      }
      return;
    }
    final picked = photo;
    if (picked == null || !mounted) return;
    setState(() {
      _photos.add(picked);
      _photoError = null;
    });
    showRizzSnackBar(context, 'Foto adicionada.');
  }

  Future<void> _managePhoto(int index) async {
    final action = await showRizzSheet<String>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SheetHeader(
            title: 'Foto ${index + 1}',
            subtitle: index == 0 ? 'Capa do produto' : 'Foto adicional',
            onClose: () => Navigator.of(context).pop(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
            child: RizzMenuGroup(
              children: [
                if (index > 0)
                  RizzListRow(
                    title: 'Tornar capa',
                    subtitle: 'Passa esta foto para a frente da galeria',
                    onTap: () => Navigator.of(context).pop('cover'),
                  ),
                RizzListRow(
                  title: 'Remover foto',
                  subtitle: _photos.length == 1
                      ? 'Mantém pelo menos uma foto no produto'
                      : 'A galeria fica sem esta foto',
                  onTap: _photos.length == 1
                      ? null
                      : () => Navigator.of(context).pop('remove'),
                  danger: true,
                  showChevron: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!mounted || action == null) return;
    setState(() {
      if (action == 'cover') {
        final slot = _photos.removeAt(index);
        _photos.insert(0, slot);
      } else {
        _photos.removeAt(index);
      }
    });
    showRizzSnackBar(
      context,
      action == 'cover' ? 'Capa atualizada.' : 'Foto removida.',
    );
  }

  static const _categoryIds = {
    'Moda / Calçado': 'moda',
    'Tecnologia': 'tecnologia',
    'Casa': 'casa',
    'Acessórios': 'acessorios',
  };

  Future<void> _publish() async {
    FocusScope.of(context).unfocus();
    final nameError = _name.text.trim().isEmpty
        ? 'Dá um nome ao produto.'
        : null;
    final price = int.tryParse(_price.text) ?? 0;
    final priceError = price <= 0 ? 'Indica um preço maior do que zero.' : null;
    final photoError = _photos.isEmpty
        ? 'Adiciona pelo menos uma foto real do produto.'
        : null;
    if (nameError != null || priceError != null || photoError != null) {
      setState(() {
        _nameError = nameError;
        _priceError = priceError;
        _photoError = photoError;
      });
      return;
    }
    setState(() {
      _nameError = null;
      _priceError = null;
      _photoError = null;
    });
    final stock = int.tryParse(_stock.text) ?? 0;
    final session = ref.read(authProvider).session;
    final storeId = session?.storeId;
    if (storeId == null) {
      showRizzSnackBar(context, 'Precisas de uma loja ativa para publicar.');
      return;
    }
    setState(() => _publishing = true);
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;

    final now = DateTime.now();
    final product = Product(
      id: 'prod-${now.microsecondsSinceEpoch}',
      name: _name.text.trim(),
      brand: session?.storeName ?? 'A minha loja',
      storeId: storeId,
      category: _categoryIds[_category] ?? 'moda',
      description: _description.text.trim(),
      price: price,
      images: List<String>.from(_photos),
      rating: 0,
      reviewCount: 0,
      isNew: true,
      stock: stock,
      details: const [],
    );
    ref.read(catalogProductsProvider.notifier).add(product);
    if (!mounted) return;
    setState(() => _publishing = false);
    showRizzSnackBar(
      context,
      '"${product.name}" publicado. Já está visível na loja.',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const RizzAppBar(title: 'Novo produto'),
      body: SafeArea(
        top: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          children: [
            const _FieldLabel('Fotos do produto'),
            const SizedBox(height: 10),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: _photos.length + 1,
                separatorBuilder: (context, index) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  if (index == _photos.length) {
                    return _AddPhotoTile(onTap: _addPhoto);
                  }
                  return _PhotoTile(
                    source: _photos[index],
                    isCover: index == 0,
                    onTap: () => _managePhoto(index),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _photos.isEmpty
                  ? 'Adiciona fotos reais do produto. A primeira será a capa.'
                  : '${_photos.length} de 6 fotos · A primeira será a capa',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: RizzColors.mutedLight, fontSize: 11),
            ),
            if (_photoError != null) ...[
              const SizedBox(height: 4),
              Text(
                _photoError!,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: RizzColors.danger, fontSize: 11),
              ),
            ],
            const SizedBox(height: 6),
            Text(
              'Nome, preço e pelo menos uma foto são obrigatórios.',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: RizzColors.mutedLight),
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Nome do produto'),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
              ),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                hintText: 'Ex.: Sapatilha Urban 01',
                errorText: _nameError,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('Preço Kz'),
                      TextField(
                        controller: _price,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                        onChanged: (_) {
                          if (_priceError != null) {
                            setState(() => _priceError = null);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: '32 500',
                          errorText: _priceError,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('Stock disponível'),
                      TextField(
                        controller: _stock,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                        ),
                        decoration: const InputDecoration(hintText: '24'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Categoria'),
            DropdownButtonFormField<String>(
              initialValue: _category,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: RizzColors.muted,
              ),
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: RizzColors.ink,
              ),
              decoration: const InputDecoration(
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              items:
                  const ['Moda / Calçado', 'Tecnologia', 'Casa', 'Acessórios']
                      .map(
                        (label) =>
                            DropdownMenuItem(value: label, child: Text(label)),
                      )
                      .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Descrição'),
            TextField(
              controller: _description,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
              decoration: const InputDecoration(
                hintText: 'Conta o que torna este produto especial: materiais, caimento, cuidados…',
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: RizzColors.canvasDeep,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: RizzColors.line),
              ),
              child: Text(
                'O produto fica visível na tua loja assim que o publicares.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 22),
            RizzButton(
              label: 'Publicar produto',
              onPressed: _publishing ? null : _publish,
              loading: _publishing,
              trailingIcon: Icons.arrow_forward_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontFamily: 'Manrope',
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: RizzColors.muted,
        ),
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.source,
    required this.isCover,
    required this.onTap,
  });

  final String source;
  final bool isCover;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: RizzImage(
              source,
              width: 96,
              height: 96,
              fit: BoxFit.cover,
              errorIconSize: 22,
            ),
          ),
          if (isCover)
            Positioned(
              left: 6,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: RizzColors.ink,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Text(
                  'CAPA',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 8,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: RizzColors.canvas,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AddPhotoTile extends StatelessWidget {
  const _AddPhotoTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 96,
        height: 96,
        decoration: BoxDecoration(
          color: RizzColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: RizzColors.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: RizzColors.sand,
                borderRadius: BorderRadius.circular(999),
              ),
              child: const Icon(
                Icons.add_rounded,
                size: 18,
                color: RizzColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Adicionar foto',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: RizzColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
