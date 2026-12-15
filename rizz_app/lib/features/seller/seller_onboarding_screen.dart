import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/photo_picker.dart';
import '../../core/widgets/rizz_app_bar.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_image.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../state/auth.dart';

class SellerOnboardingScreen extends ConsumerStatefulWidget {
  const SellerOnboardingScreen({super.key});

  @override
  ConsumerState<SellerOnboardingScreen> createState() =>
      _SellerOnboardingScreenState();
}

class _SellerOnboardingScreenState
    extends ConsumerState<SellerOnboardingScreen> {
  late final TextEditingController _name;
  final _bio = TextEditingController();
  final _location = TextEditingController(text: 'Luanda');
  String? _cover;
  String? _nameError;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final session = ref.read(authProvider).session;
    final suggestion = session == null
        ? ''
        : session.name.toLowerCase().contains('studio')
        ? session.name
        : '${session.name} Studio';
    _name = TextEditingController(text: suggestion);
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
    setState(() => _cover = picked);
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _nameError = 'Dá um nome à tua loja.');
      return;
    }
    setState(() {
      _nameError = null;
      _loading = true;
    });
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;
    final auth = ref.read(authProvider.notifier);
    final session = ref.read(authProvider).session;
    if (session != null && session.hasStore) {
      if (session.canSell) auth.switchMode(AppMode.vendedor);
      setState(() => _loading = false);
      context.go('/seller');
      return;
    }
    final created = auth.createStore(
      name: name,
      bio: _bio.text,
      location: _location.text,
      coverAsset: _cover ?? '',
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!created) {
      showRizzSnackBar(
        context,
        'Não foi possível criar a loja. Tenta novamente.',
        error: true,
      );
      return;
    }
    showRizzSnackBar(
      context,
      'Loja criada. Já podes publicar o primeiro produto.',
    );
    context.go('/seller');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = ref.watch(authProvider).session;
    final alreadyHasStore = session?.hasStore ?? false;
    final preview = _name.text.trim().isEmpty
        ? 'A tua loja'
        : _name.text.trim();
    final location = _location.text.trim().isEmpty
        ? 'Luanda'
        : _location.text.trim();

    return Scaffold(
      backgroundColor: RizzColors.canvas,
      appBar: const RizzAppBar(title: 'Criar loja'),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                children: [
                  const Text(
                    'VENDER NO RIZZ',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.2,
                      color: RizzColors.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    alreadyHasStore
                        ? 'A tua loja já está pronta.'
                        : 'A tua loja,\nem minutos.',
                    style: theme.textTheme.displaySmall,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    alreadyHasStore
                        ? 'Esta loja está ligada à tua conta. Abre o painel '
                              'para gerir produtos, pedidos e finanças.'
                        : 'Escolhe o nome, uma foto de capa e a localização. '
                              'Podes mudar tudo mais tarde em A minha loja.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: RizzColors.muted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (alreadyHasStore)
                    _StoreSummary(
                      name: session?.storeName ?? 'A tua loja',
                      location: location,
                    )
                  else ...[
                    _CoverPicker(
                      cover: _cover,
                      name: preview,
                      location: location,
                      onTap: _pickCover,
                    ),
                    const SizedBox(height: 20),
                    const _FieldLabel('Nome da loja'),
                    TextField(
                      controller: _name,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) {
                        setState(() {
                          if (_nameError != null) _nameError = null;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Ex.: Kota Studio',
                        errorText: _nameError,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel('Descrição'),
                    TextField(
                      controller: _bio,
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        hintText: 'O que vendes? Ex.: sapatilhas e acessórios urbanos.',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const _FieldLabel('Localização'),
                    TextField(
                      controller: _location,
                      textInputAction: TextInputAction.done,
                      textCapitalization: TextCapitalization.words,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        hintText: 'Ex.: Talatona, Luanda',
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'A loja fica ativa assim que a criares. Podes publicar '
                      'produtos logo a seguir.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: RizzColors.mutedLight,
                        height: 1.5,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
              decoration: const BoxDecoration(
                color: RizzColors.canvas,
                border: Border(top: BorderSide(color: RizzColors.line)),
              ),
              child: RizzButton(
                label: alreadyHasStore ? 'Abrir o meu painel' : 'Criar loja',
                icon: Icons.arrow_forward_rounded,
                loading: _loading,
                onPressed: _loading ? null : _submit,
                height: 52,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CoverPicker extends StatelessWidget {
  const _CoverPicker({
    required this.cover,
    required this.name,
    required this.location,
    required this.onTap,
  });

  final String? cover;
  final String name;
  final String location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 168,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (cover == null)
                const ColoredBox(color: RizzColors.ink)
              else
                RizzImage(cover!, fit: BoxFit.cover),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x220C1310), Color(0xD10C1310)],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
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
                    cover == null ? 'ADICIONAR CAPA' : 'TROCAR CAPA',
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
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: RizzColors.canvas,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        initials(name),
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 17,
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
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: 'Sora',
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: RizzColors.canvas,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$location · Loja RIZZ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 11,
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
        ),
      ),
    );
  }
}

class _StoreSummary extends StatelessWidget {
  const _StoreSummary({required this.name, required this.location});

  final String name;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RizzColors.ink,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: RizzColors.canvas,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initials(name),
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: RizzColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: RizzColors.canvas,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$location · Loja ativa',
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: RizzColors.mutedLight,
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
