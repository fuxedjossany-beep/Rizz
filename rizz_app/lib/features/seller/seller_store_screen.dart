import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/theme/rizz_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/photo_picker.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_list_row.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/store.dart';
import '../../state/auth.dart';
import '../../state/providers.dart';
import 'seller_widgets.dart';

class SellerStoreScreen extends ConsumerStatefulWidget {
  const SellerStoreScreen({super.key});

  @override
  ConsumerState<SellerStoreScreen> createState() => _SellerStoreScreenState();
}

class _SellerStoreScreenState extends ConsumerState<SellerStoreScreen> {
  Future<void> _editStore(Store store) async {
    final draft = await showRizzSheet<_StoreDraft>(
      context,
      _StoreEditSheet(store: store),
    );
    if (draft == null || !mounted) return;
    final saved = ref
        .read(authProvider.notifier)
        .updateStore(
          name: draft.name,
          bio: draft.bio,
          location: draft.location,
          coverAsset: draft.cover,
        );
    showRizzSnackBar(
      context,
      saved ? 'Loja atualizada.' : 'Não foi possível guardar a loja.',
      error: !saved,
    );
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Terminar sessão?'),
        content: const Text(
          'Vais sair da conta de vendedor neste dispositivo. Podes voltar a entrar quando quiseres.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(
              'Terminar',
              style: TextStyle(color: RizzColors.danger),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    ref.read(authProvider.notifier).logout();
    if (!mounted) return;
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authProvider).session;
    Store? store;
    for (final item in ref.watch(storesProvider)) {
      if (item.id == session?.storeId) store = item;
    }
    final storeName = store?.name ?? session?.storeName ?? 'A minha loja';
    final location = (store?.location.isNotEmpty ?? false)
        ? store!.location
        : 'Luanda';
    final open = session?.storeOpen ?? true;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
          children: [
            SellerPageHeading(
              title: 'A minha loja',
              trailing: SellerAccountButton(name: storeName, size: 44),
            ),
            const SizedBox(height: 16),
            _StoreCard(
              storeName: storeName,
              cover: store?.coverAsset ?? '',
              colorHex: store?.colorHex ?? '#14503B',
              location: location,
              verified: store?.verified ?? false,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: RizzColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: RizzColors.line),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          open ? 'Loja aberta' : 'Loja fechada',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(
                          open
                              ? 'Os clientes podem comprar agora'
                              : 'Não recebes novos pedidos',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: open,
                    activeThumbColor: RizzColors.canvas,
                    activeTrackColor: RizzColors.ink,
                    onChanged: (value) {
                      ref.read(authProvider.notifier).setStoreOpen(value);
                      showRizzSnackBar(
                        context,
                        value
                            ? 'Loja aberta. Já podes receber pedidos.'
                            : 'Loja fechada. Não recebes novos pedidos.',
                      );
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'GESTÃO DA LOJA',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 9.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.8,
                color: RizzColors.mutedLight,
              ),
            ),
            const SizedBox(height: 8),
            RizzMenuGroup(
              children: [
                RizzListRow(
                  title: 'Dados da loja',
                  subtitle: 'Nome, descrição, capa e localização',
                  onTap: store == null ? null : () => _editStore(store!),
                ),
                RizzListRow(
                  title: 'Pagamentos e recebimentos',
                  subtitle: 'IBAN, Multicaixa, histórico',
                  onTap: () => context.push('/seller/finance'),
                ),
                RizzListRow(
                  title: 'Envio e entregas',
                  subtitle: 'Zonas, prazos e taxas',
                  onTap: () => context.push('/seller/shipping'),
                ),
                RizzListRow(
                  title: 'Cupões e promoções',
                  subtitle: 'Cria campanhas para a tua loja',
                  onTap: () => context.push('/seller/promotions'),
                ),
                RizzListRow(
                  title: 'Suporte',
                  subtitle: 'Fala com a equipa RIZZ',
                  onTap: () => context.push('/help'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            RizzButton(
              label: 'Ver loja pública',
              onPressed: store == null
                  ? null
                  : () => context.push('/store/${store!.id}'),
              variant: RizzButtonVariant.secondary,
              icon: Icons.open_in_new_rounded,
              height: 50,
              fontSize: 13.5,
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: _logout,
                style: TextButton.styleFrom(
                  foregroundColor: RizzColors.danger,
                  textStyle: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('Terminar sessão'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreCard extends StatelessWidget {
  const _StoreCard({
    required this.storeName,
    required this.cover,
    required this.colorHex,
    required this.location,
    required this.verified,
  });

  final String storeName;
  final String cover;
  final String colorHex;
  final String location;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(RizzRadii.panel),
      child: Stack(
        children: [
          SizedBox(
            height: 150,
            width: double.infinity,
            child: RizzImage(
              cover,
              fit: BoxFit.cover,
              errorColor: colorFromHex(colorHex),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    RizzColors.ink.withValues(alpha: 0.05),
                    RizzColors.ink.withValues(alpha: 0.78),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 14,
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: RizzColors.canvas,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: RizzColors.canvas, width: 2),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initials(storeName),
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: RizzColors.ink,
                    ),
                  ),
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
                              storeName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                                color: RizzColors.canvas,
                              ),
                            ),
                          ),
                          if (verified) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.verified_rounded,
                              size: 16,
                              color: RizzColors.canvas,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '$location · Loja RIZZ',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: RizzColors.canvas.withValues(alpha: 0.82),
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
    );
  }
}

class _StoreDraft {
  const _StoreDraft({
    required this.name,
    required this.bio,
    required this.location,
    required this.cover,
  });

  final String name;
  final String bio;
  final String location;
  final String cover;
}

class _StoreEditSheet extends StatefulWidget {
  const _StoreEditSheet({required this.store});

  final Store store;

  @override
  State<_StoreEditSheet> createState() => _StoreEditSheetState();
}

class _StoreEditSheetState extends State<_StoreEditSheet> {
  late final TextEditingController _name;
  late final TextEditingController _bio;
  late final TextEditingController _location;
  late String _cover;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.store.name);
    _bio = TextEditingController(text: widget.store.bio);
    _location = TextEditingController(text: widget.store.location);
    _cover = widget.store.coverAsset;
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickCover() async {
    String? picked;
    try {
      picked = await pickPhotoDataUri(maxWidth: 1600, quality: 74);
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
    if (picked == null || !mounted) return;
    setState(() => _cover = picked!);
  }

  void _save() {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _error = 'O nome da loja é demasiado curto.');
      return;
    }
    Navigator.of(context).pop(
      _StoreDraft(
        name: name,
        bio: _bio.text,
        location: _location.text,
        cover: _cover,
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
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetHeader(
              title: 'Dados da loja',
              subtitle: 'Nome, capa e localização aparecem na loja pública e nas encomendas.',
            ),
            const SizedBox(height: 6),
            GestureDetector(
              onTap: _pickCover,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 108,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      RizzImage(
                        _cover,
                        fit: BoxFit.cover,
                        errorColor: RizzColors.imageBg,
                      ),
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x140C1310), Color(0xB30C1310)],
                          ),
                        ),
                      ),
                      Positioned(
                        left: 12,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: RizzColors.canvas,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _cover.isEmpty ? 'ADICIONAR CAPA' : 'TROCAR CAPA',
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: RizzColors.ink,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: false,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: 'Nome da loja',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bio,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Descrição',
                hintText: 'O que vendes?',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _location,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Localização',
                hintText: 'Ex.: Talatona, Luanda',
              ),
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
    );
  }
}
