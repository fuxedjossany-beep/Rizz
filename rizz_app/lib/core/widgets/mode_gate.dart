import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../state/auth.dart';
import '../theme/rizz_colors.dart';
import 'rizz_buttons.dart';

enum _GateKind { toBuyer, toSeller, noStore, suspended, signIn }

/// Full-screen explanation shown instead of a silent redirect when someone
/// lands on the other mode's area. It keeps the URL and lets the person choose.
class ModeGate extends ConsumerWidget {
  const ModeGate._({required this._kind, this.storeName});

  const ModeGate.toBuyer() : this._(kind: _GateKind.toBuyer);

  const ModeGate.toSeller() : this._(kind: _GateKind.toSeller);

  const ModeGate.noStore() : this._(kind: _GateKind.noStore);

  const ModeGate.suspended({String? storeName})
    : this._(kind: _GateKind.suspended, storeName: storeName);

  const ModeGate.signIn() : this._(kind: _GateKind.signIn);

  final _GateKind _kind;
  final String? storeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.read(authProvider.notifier);
    final session = ref.watch(authProvider).session;
    final store = storeName ?? session?.storeName ?? 'a tua loja';

    return switch (_kind) {
      _GateKind.toBuyer => _Gate(
        icon: Icons.shopping_bag_outlined,
        eyebrow: 'MODO VENDEDOR',
        title: 'Estás em modo vendedor',
        message:
            'Para comprar, volta ao modo comprador. O teu carrinho e os teus '
            'favoritos ficam como estão.',
        primaryLabel: 'Mudar para comprador',
        primaryIcon: Icons.swap_horiz_rounded,
        onPrimary: () => auth.switchMode(AppMode.comprador),
        secondaryLabel: 'Voltar ao painel',
        onSecondary: () => context.go('/seller'),
      ),
      _GateKind.toSeller => _Gate(
        icon: Icons.storefront_outlined,
        eyebrow: 'MODO COMPRADOR',
        title: 'Abre o teu painel',
        message:
            'Entra no modo vendedor para gerir $store, os produtos e os '
            'pedidos. Continuas na mesma conta.',
        primaryLabel: 'Mudar para vendedor',
        primaryIcon: Icons.swap_horiz_rounded,
        onPrimary: () => auth.switchMode(AppMode.vendedor),
        secondaryLabel: 'Continuar a comprar',
        onSecondary: () => context.go('/'),
      ),
      _GateKind.noStore => _Gate(
        icon: Icons.add_business_outlined,
        eyebrow: 'VENDER NO RIZZ',
        title: 'Abre a tua loja',
        message:
            'Cria a tua loja em minutos e começa a vender para toda a Angola. '
            'Podes continuar a comprar com a mesma conta.',
        primaryLabel: 'Começar a vender',
        primaryIcon: Icons.arrow_forward_rounded,
        onPrimary: () => context.push('/seller/onboarding'),
        secondaryLabel: 'Explorar primeiro',
        onSecondary: () => context.go('/'),
      ),
      _GateKind.suspended => _Gate(
        icon: Icons.storefront_outlined,
        eyebrow: 'LOJA SUSPENSA',
        title: 'A loja $store está suspensa',
        message:
            'Não é possível vender enquanto a suspensão estiver ativa. '
            'Entretanto continuas a poder comprar normalmente.',
        primaryLabel: 'Falar com o suporte',
        primaryIcon: Icons.arrow_forward_rounded,
        onPrimary: () => context.push('/help'),
        secondaryLabel: 'Continuar a comprar',
        onSecondary: () => context.go('/'),
      ),
      _GateKind.signIn => _Gate(
        icon: Icons.login_rounded,
        eyebrow: 'VENDER NO RIZZ',
        title: 'Entra para vender',
        message:
            'A tua loja vive na tua conta. Entra ou cria conta para abrir o '
            'painel de vendedor.',
        primaryLabel: 'Entrar',
        primaryIcon: Icons.arrow_forward_rounded,
        onPrimary: () => context.go('/login'),
        secondaryLabel: 'Explorar sem conta',
        onSecondary: () => context.go('/'),
      ),
    };
  }
}

class _Gate extends StatelessWidget {
  const _Gate({
    required this.icon,
    required this.eyebrow,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });

  final IconData icon;
  final String eyebrow;
  final String title;
  final String message;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: RizzColors.canvas,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: RizzColors.sand,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, size: 28, color: RizzColors.ink),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  eyebrow,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.2,
                    color: RizzColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                Text(title, style: Theme.of(context).textTheme.headlineLarge),
                const SizedBox(height: 10),
                Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: RizzColors.muted, height: 1.5),
                ),
                const SizedBox(height: 28),
                RizzButton(
                  label: primaryLabel,
                  icon: primaryIcon,
                  onPressed: onPrimary,
                  height: 50,
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: onSecondary,
                  style: TextButton.styleFrom(
                    minimumSize: const Size.fromHeight(46),
                    foregroundColor: RizzColors.muted,
                  ),
                  child: Text(
                    secondaryLabel,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps a buyer-only route. Sellers see the gate instead of the screen, and
/// the gate switches mode in place — no redirect, no lost URL.
class BuyerOnly extends ConsumerWidget {
  const BuyerOnly({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(authProvider).activeMode;
    if (mode == AppMode.vendedor) return const ModeGate.toBuyer();
    return child;
  }
}
