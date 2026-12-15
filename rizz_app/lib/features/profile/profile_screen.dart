import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/rizz_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/rizz_buttons.dart';
import '../../core/widgets/rizz_list_row.dart';
import '../../core/widgets/rizz_sheet.dart';
import '../../data/models/coupon.dart';
import '../../data/models/user_profile.dart';
import '../../state/auth.dart';
import '../../state/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  void _editProfile(BuildContext context) {
    showRizzSheet<void>(context, const _EditProfileSheet());
  }

  void _logout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Terminar sessão?'),
        content: const Text(
          'Vais sair da tua conta RIZZ neste dispositivo. Os teus dados ficam guardados para a próxima visita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              ref.read(authProvider.notifier).logout();
              showRizzSnackBar(context, 'Sessão terminada. Até breve!');
              context.go('/login');
            },
            child: const Text(
              'Terminar',
              style: TextStyle(color: RizzColors.danger),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final session = ref.watch(authProvider).session;
    final addresses = ref.watch(addressesProvider);
    final orders = ref.watch(ordersProvider);
    final favorites = ref.watch(favoritesProvider);
    final unread = ref
        .watch(notificationsProvider)
        .where((n) => !n.read)
        .length;
    final defaultAddress = addresses.isEmpty
        ? null
        : addresses.firstWhere(
            (address) => address.isDefault,
            orElse: () => addresses.first,
          );

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text(
                    'Perfil',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
                RizzIconButton(
                  icon: Icons.settings_outlined,
                  badge: false,
                  onTap: () => context.push('/settings'),
                  tooltip: 'Definições',
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ProfileHero(profile: profile, onEdit: () => _editProfile(context)),
            if (session != null) ...[
              const SizedBox(height: 12),
              _ModePill(
                session: session,
                onTap: () {
                  if (!session.hasStore) {
                    context.push('/seller/onboarding');
                    return;
                  }
                  showRizzSheet<void>(
                    context,
                    _SellerModeSheet(
                      storeName: session.storeName ?? 'a tua loja',
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 12),
            _BalanceCard(
              balance: profile.balance,
              onTap: () => context.push('/wallet'),
            ),
            const SizedBox(height: 12),
            _StatsRow(
              orders: orders.length,
              favorites: favorites.length,
              coupons: kCoupons.length,
            ),
            const SizedBox(height: 18),
            _AddressStrip(
              label: defaultAddress == null
                  ? 'Adicionar endereço de entrega'
                  : '${defaultAddress.label} · ${defaultAddress.neighborhood}',
              onTap: () => context.push('/addresses'),
            ),
            const SizedBox(height: 24),
            const _GroupLabel('A minha conta'),
            const SizedBox(height: 8),
            RizzMenuGroup(
              children: [
                RizzListRow(
                  title: 'As minhas encomendas',
                  subtitle: orders.isEmpty
                      ? 'Ainda não fizeste compras'
                      : '${orders.length} ${orders.length == 1 ? 'encomenda' : 'encomendas'}',
                  onTap: () => context.push('/orders'),
                ),
                RizzListRow(
                  title: 'Favoritos',
                  subtitle:
                      '${favorites.length} ${favorites.length == 1 ? 'peça guardada' : 'peças guardadas'}',
                  onTap: () => context.go('/favorites'),
                ),
                RizzListRow(
                  title: 'Endereços',
                  subtitle:
                      '${addresses.length} ${addresses.length == 1 ? 'endereço' : 'endereços'}',
                  onTap: () => context.push('/addresses'),
                ),
                RizzListRow(
                  title: 'Carteira RIZZ',
                  subtitle: formatKz(profile.balance),
                  onTap: () => context.push('/wallet'),
                ),
                RizzListRow(
                  title: 'Cupões',
                  subtitle: '${kCoupons.length} cupões disponíveis',
                  onTap: () => context.push('/coupons'),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const _GroupLabel('Preferências'),
            const SizedBox(height: 8),
            RizzMenuGroup(
              children: [
                RizzListRow(
                  title: 'Notificações',
                  subtitle: unread == 0
                      ? 'Estás em dia'
                      : '$unread ${unread == 1 ? 'nova' : 'novas'} por ler',
                  trailing: unread > 0
                      ? Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: RizzColors.ink,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '$unread',
                            style: const TextStyle(
                              fontFamily: 'Manrope',
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: RizzColors.canvas,
                            ),
                          ),
                        )
                      : null,
                  onTap: () => context.push('/notifications'),
                ),
                RizzListRow(
                  title: 'Definições',
                  subtitle: 'Privacidade, idioma e preferências',
                  onTap: () => context.push('/settings'),
                ),
                RizzListRow(
                  title: 'Ajuda e suporte',
                  subtitle: 'Perguntas frequentes e contacto',
                  onTap: () => context.push('/help'),
                ),
              ],
            ),
            const SizedBox(height: 22),
            RizzMenuGroup(
              children: [
                RizzListRow(
                  title: 'Terminar sessão',
                  danger: true,
                  showChevron: false,
                  onTap: () => _logout(context, ref),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'RIZZ Store · versão 1.4.1',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontSize: 10.5, color: RizzColors.mutedLight),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({required this.profile, required this.onEdit});

  final UserProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: RizzColors.ink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: RizzColors.canvas,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: RizzColors.canvas.withValues(alpha: 0.18),
                    width: 2,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  initials(profile.name),
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.8,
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
                      profile.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.5,
                        color: RizzColors.canvas,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      profile.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: RizzColors.canvas.withValues(alpha: 0.62),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      profile.tier.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        color: RizzColors.canvas.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onEdit,
                style: TextButton.styleFrom(
                  foregroundColor: RizzColors.canvas,
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Editar',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: RizzColors.canvas.withValues(alpha: 0.07),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    profile.phone,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: RizzColors.canvas,
                    ),
                  ),
                ),
                Text(
                  '${profile.points} pontos',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: RizzColors.canvas.withValues(alpha: 0.7),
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

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.balance, required this.onTap});

  final int balance;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RizzColors.card,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: RizzColors.line),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo para compras',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 1),
                    Text(
                      formatKz(balance),
                      style: const TextStyle(
                        fontFamily: 'Sora',
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        color: RizzColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Ver',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: RizzColors.mutedLight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({
    required this.orders,
    required this.favorites,
    required this.coupons,
  });

  final int orders;
  final int favorites;
  final int coupons;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: RizzColors.line),
      ),
      child: Row(
        children: [
          _Stat(value: '$orders', label: 'Encomendas'),
          _StatDivider(),
          _Stat(value: '$favorites', label: 'Favoritos'),
          _StatDivider(),
          _Stat(value: '$coupons', label: 'Cupões'),
        ],
      ),
    );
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
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 17,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              color: RizzColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 28, color: RizzColors.line);
  }
}

class _AddressStrip extends StatelessWidget {
  const _AddressStrip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RizzColors.canvasDeep,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: RizzColors.ink,
                  ),
                ),
              ),
              const Text(
                'Alterar',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: RizzColors.muted,
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: RizzColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        fontFamily: 'Manrope',
        fontSize: 9.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
        color: RizzColors.muted,
      ),
    );
  }
}

class _EditProfileSheet extends ConsumerStatefulWidget {
  const _EditProfileSheet();

  @override
  ConsumerState<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends ConsumerState<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(profileProvider);
    _name = TextEditingController(text: profile.name);
    _phone = TextEditingController(text: profile.phone);
    _email = TextEditingController(text: profile.email);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    ref
        .read(profileProvider.notifier)
        .update(
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          email: _email.text.trim(),
        );
    HapticFeedback.selectionClick();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Perfil atualizado.')));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHeader(
              title: 'Editar perfil',
              subtitle: 'Mantém os teus dados sempre atualizados.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nome completo',
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
                    ),
                    validator: (value) => (value ?? '').trim().length < 3
                        ? 'Escreve o teu nome completo.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Telefone',
                      prefixIcon: Icon(Icons.phone_outlined, size: 18),
                    ),
                    validator: (value) => (value ?? '').trim().length < 9
                        ? 'Escreve um número válido.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'E-mail',
                      prefixIcon: Icon(Icons.mail_outline_rounded, size: 18),
                    ),
                    validator: (value) {
                      final email = (value ?? '').trim();
                      if (email.isEmpty) return 'Escreve o teu e-mail.';
                      if (!email.contains('@') || !email.contains('.')) {
                        return 'Esse e-mail não parece válido.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  RizzButton(
                    label: 'Guardar alterações',
                    icon: Icons.check_rounded,
                    onPressed: _save,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One quiet entry point under the profile hero: either "you are in buyer mode,
/// switch" or "open your store". No competing calls to action.
class _ModePill extends StatelessWidget {
  const _ModePill({required this.session, required this.onTap});

  final AuthSession session;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasStore = session.hasStore;
    final canSell = session.canSell;
    return Semantics(
      button: true,
      label: !hasStore
          ? 'Vender no RIZZ. Criar a tua loja.'
          : canSell
          ? 'Modo comprador ativo. Mudar para modo vendedor.'
          : 'Loja suspensa. Ver estado da loja.',
      child: Material(
        color: RizzColors.card,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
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
                        !hasStore
                            ? 'VENDER NO RIZZ'
                            : canSell
                            ? 'MODO COMPRADOR'
                            : 'LOJA SUSPENSA',
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                          color: RizzColors.muted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        !hasStore
                            ? 'Cria a tua loja em minutos'
                            : canSell
                            ? 'Mudar para vendedor'
                            : 'Ver estado da loja',
                        style: const TextStyle(
                          fontFamily: 'Manrope',
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: RizzColors.ink,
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
        ),
      ),
    );
  }
}

class _SellerModeSheet extends ConsumerWidget {
  const _SellerModeSheet({required this.storeName});

  final String storeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final session = ref.watch(authProvider).session;
    final status = session?.storeStatus.label ?? 'Loja ativa';
    final canSell = session?.canSell ?? false;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetHeader(
            title: canSell ? 'Abrir modo vendedor' : 'Loja suspensa',
            subtitle: canSell
                ? 'Geres $storeName sem sair da mesma conta.'
                : 'Fala com o suporte para reativar $storeName.',
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RizzColors.ink,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: RizzColors.canvas,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    size: 20,
                    color: RizzColors.ink,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        storeName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Sora',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: RizzColors.canvas,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        status,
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: canSell ? RizzColors.greenSoft : RizzColors.blueSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    canSell ? 'ATIVA' : 'SUSPENSA',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: canSell ? RizzColors.green : RizzColors.blue,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Continuas a comprar normalmente. O carrinho, os favoritos e as '
            'encomendas ficam como estão.',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: RizzColors.muted, height: 1.5),
          ),
          const SizedBox(height: 18),
          RizzButton(
            label: canSell ? 'Mudar para vendedor' : 'Ver estado da loja',
            icon: canSell
                ? Icons.swap_horiz_rounded
                : Icons.storefront_outlined,
            onPressed: () {
              if (canSell) {
                ref.read(authProvider.notifier).switchMode(AppMode.vendedor);
              }
              navigator.pop();
              router.go('/seller');
            },
          ),
          TextButton(
            onPressed: () => navigator.pop(),
            style: TextButton.styleFrom(
              minimumSize: const Size.fromHeight(44),
              foregroundColor: RizzColors.muted,
            ),
            child: const Text(
              'Agora não',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
