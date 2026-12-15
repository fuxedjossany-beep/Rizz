import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/order.dart';
import '../data/models/product.dart';
import '../data/seller_data.dart';
import 'auth.dart';
import 'providers.dart';

/// Products shown in the seller panel. They are the exact same [Product]
/// objects the public catalogue uses, filtered by the store that owns them.
final sellerProductsProvider = Provider<List<Product>>((ref) {
  final storeId = ref.watch(authProvider).session?.storeId;
  if (storeId == null) return const [];
  return ref
      .watch(catalogProductsProvider)
      .where((product) => product.storeId == storeId)
      .toList();
});

/// The seller order list is a projection of the buyer orders. Marking an order
/// as sent or delivered writes to [ordersProvider], so the buyer timeline and
/// the seller panel update together and survive a restart.
class SellerOrdersController extends Notifier<List<SellerOrder>> {
  @override
  List<SellerOrder> build() {
    final session = ref.watch(authProvider).session;
    final storeId = session?.storeId;
    if (storeId == null) return const [];
    final storeName =
        session?.storeName ??
        ref.watch(catalogProvider).storeById(storeId).name;
    final orders = ref.watch(ordersProvider);
    return [
      for (final order in orders)
        if (order.items.any(
          (item) =>
              item.storeId == storeId ||
              (item.storeId.isEmpty && item.storeName == storeName),
        ))
          SellerOrder.fromOrder(order, storeId: storeId, storeName: storeName),
    ];
  }

  SellerOrder? byId(String id) {
    for (final order in state) {
      if (order.id == id) return order;
    }
    return null;
  }

  /// Moves the store's part of the order one step forward:
  /// a preparar → a caminho → entregue.
  bool advance(String orderId) {
    final session = ref.read(authProvider).session;
    final storeId = session?.storeId;
    if (storeId == null) return false;
    final order = ref.read(ordersProvider.notifier).byId(orderId);
    if (order == null) return false;
    final current = sellerStatusFromOrder(order.statusForStore(storeId));
    final next = current.nextOrderStatus;
    if (next == null) return false;
    ref.read(ordersProvider.notifier).updateStoreStatus(orderId, storeId, next);
    return true;
  }

  void markReady(String orderId) => advance(orderId);
}

final sellerOrdersProvider =
    NotifierProvider<SellerOrdersController, List<SellerOrder>>(
      SellerOrdersController.new,
    );

/// Number of orders still waiting for the store to ship them, used by the
/// seller bottom navigation badge.
int sellerPendingCount(List<SellerOrder> orders) =>
    orders.where((order) => order.status.isPreparing).length;

/// Convenience list used by screens that already know the store id.
List<Order> ordersForStore(List<Order> orders, String storeId) => orders
    .where((order) => order.items.any((item) => item.storeId == storeId))
    .toList();
