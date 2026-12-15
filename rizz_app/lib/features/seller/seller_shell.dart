import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/mode_gate.dart';
import '../../data/seller_data.dart';
import '../../state/auth.dart';
import '../../state/seller_providers.dart';
import 'seller_bottom_nav.dart';

class SellerShell extends ConsumerWidget {
  const SellerShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final session = auth.session;

    if (session == null) return const ModeGate.signIn();
    if (!session.hasStore) return const ModeGate.noStore();
    if (!session.canSell) {
      return ModeGate.suspended(storeName: session.storeName);
    }
    if (session.activeMode != AppMode.vendedor) {
      return const ModeGate.toSeller();
    }

    final pending = ref
        .watch(sellerOrdersProvider)
        .where((order) => order.status.isPreparing)
        .length;
    return PopScope(
      // Back leaves the seller mode instead of the app: the account still
      // exists, it just returns to the shop side.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        ref.read(authProvider.notifier).switchMode(AppMode.comprador);
        context.go('/');
      },
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: SellerBottomNav(
          currentIndex: navigationShell.currentIndex,
          badgeCount: pending,
          onTap: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
        ),
      ),
    );
  }
}
