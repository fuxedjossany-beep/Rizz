import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/rizz_colors.dart';
import '../core/widgets/mode_gate.dart';
import '../features/addresses/addresses_screen.dart';
import '../features/auth/login_screen.dart';
import '../features/auth/splash_screen.dart';
import '../features/cart/cart_screen.dart';
import '../features/checkout/checkout_screen.dart';
import '../features/coupons/coupons_screen.dart';
import '../features/explore/explore_screen.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/help/help_screen.dart';
import '../features/home/home_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/orders/order_detail_screen.dart';
import '../features/orders/order_success_screen.dart';
import '../features/orders/orders_screen.dart';
import '../features/product/product_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/seller/seller_dashboard_screen.dart';
import '../features/seller/seller_finance_screen.dart';
import '../features/seller/seller_new_product_screen.dart';
import '../features/seller/seller_onboarding_screen.dart';
import '../features/seller/seller_order_detail_screen.dart';
import '../features/seller/seller_orders_screen.dart';
import '../features/seller/seller_products_screen.dart';
import '../features/seller/seller_promotions_screen.dart';
import '../features/seller/seller_shipping_screen.dart';
import '../features/seller/seller_shell.dart';
import '../features/seller/seller_store_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/store/store_screen.dart';
import '../features/wallet/wallet_screen.dart';
import '../state/auth.dart';
import 'app_shell.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

/// On the web the URL is the source of truth, so links such as
/// `/product/sneaker-urban-01` open the right screen. On mobile the app always
/// starts at the splash screen, which routes by the saved session.
String _initialLocation() {
  if (!kIsWeb) return '/splash';
  final path = Uri.base.path;
  if (path.isEmpty || path == '/' || path.endsWith('/index.html')) {
    return '/splash';
  }
  return path;
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: _initialLocation(),
    refreshListenable: authRefresh,
    redirect: (context, state) {
      final auth = ref.read(authProvider);
      final location = state.matchedLocation;
      final isPublic = location == '/splash' || location == '/login';
      // Signed out: guests can browse the buyer app, everyone else logs in.
      if (!auth.isSignedIn) {
        if (isPublic) return null;
        if (auth.guest) return null;
        return '/login';
      }

      // Signed in: the splash/login pair go to the last active mode. Crossing
      // between buyer and seller areas is handled by the ModeGate widgets, so
      // this redirect stays small and cannot loop.
      if (isPublic) return auth.homeLocation;
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: SplashScreen()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            const NoTransitionPage(child: LoginScreen()),
      ),

      /* ------------------------------ BUYER ------------------------------ */
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: HomeScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                pageBuilder: (context, state) {
                  final query = state.uri.queryParameters;
                  final sort = query['sort'] ?? 'relevance';
                  final category = query['category'] ?? 'todos';
                  final focus = query['focus'] == '1';
                  return NoTransitionPage(
                    child: ExploreScreen(
                      key: ValueKey('explore-$sort-$category-$focus'),
                      initialCategory: category,
                      initialSort: sort,
                      autofocus: focus,
                    ),
                  );
                },
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: FavoritesScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/cart',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: CartScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: ProfileScreen()),
              ),
            ],
          ),
        ],
      ),

      /* ----------------------------- SELLER ----------------------------- */
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            SellerShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/seller',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SellerDashboardScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/seller/products',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SellerProductsScreen()),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const SellerNewProductScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/seller/orders',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SellerOrdersScreen()),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => SellerOrderDetailScreen(
                      orderId: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/seller/store',
                pageBuilder: (context, state) =>
                    const NoTransitionPage(child: SellerStoreScreen()),
              ),
            ],
          ),
        ],
      ),

      /* ---------------------------- DETAILS ----------------------------- */
      GoRoute(
        path: '/seller/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SellerOnboardingScreen(),
      ),
      GoRoute(
        path: '/seller/finance',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SellerFinanceScreen(),
      ),
      GoRoute(
        path: '/seller/shipping',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SellerShippingScreen(),
      ),
      GoRoute(
        path: '/seller/promotions',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SellerPromotionsScreen(),
      ),
      GoRoute(
        path: '/product/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            ProductScreen(productId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/store/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) =>
            StoreScreen(storeId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/checkout',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BuyerOnly(child: CheckoutScreen()),
      ),
      GoRoute(
        path: '/order-success/:id',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => BuyerOnly(
          child: OrderSuccessScreen(orderId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/orders',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BuyerOnly(child: OrdersScreen()),
        routes: [
          GoRoute(
            path: ':id',
            parentNavigatorKey: _rootNavigatorKey,
            builder: (context, state) => BuyerOnly(
              child: OrderDetailScreen(orderId: state.pathParameters['id']!),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/wallet',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BuyerOnly(child: WalletScreen()),
      ),
      GoRoute(
        path: '/addresses',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BuyerOnly(child: AddressesScreen()),
      ),
      GoRoute(
        path: '/notifications',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/settings',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/coupons',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const BuyerOnly(child: CouponsScreen()),
      ),
      GoRoute(
        path: '/help',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const HelpScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: RizzColors.card,
                    shape: BoxShape.circle,
                    border: Border.all(color: RizzColors.line),
                  ),
                  child: const Icon(
                    Icons.explore_off_outlined,
                    size: 34,
                    color: RizzColors.ink,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Página não encontrada',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'O link que seguiste já não existe ou mudou de lugar.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: RizzColors.muted),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: 220,
                  height: 48,
                  child: FilledButton(
                    onPressed: () => context.go('/'),
                    child: const Text('Voltar ao início'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});
