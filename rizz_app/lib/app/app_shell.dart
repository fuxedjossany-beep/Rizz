import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/mode_gate.dart';
import '../../core/widgets/rizz_bottom_nav.dart';
import '../../state/auth.dart';
import '../../state/providers.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (auth.activeMode == AppMode.vendedor) {
      return const ModeGate.toBuyer();
    }
    final cartCount = ref.watch(cartProvider).itemCount;
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: RizzBottomNav(
        currentIndex: navigationShell.currentIndex,
        cartCount: cartCount,
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
