import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/catalog_repository.dart';
import '../data/models/activity.dart';
import '../data/models/address.dart';
import '../data/models/cart.dart';
import '../data/models/coupon.dart';
import '../data/models/order.dart';
import '../data/models/product.dart';
import '../data/models/store.dart';
import '../data/models/user_profile.dart';
import '../data/seed_data.dart';
import 'auth.dart';
import 'preferences.dart';
import 'seller_settings.dart';

export 'preferences.dart';

class CatalogController extends Notifier<List<Product>> {
  @override
  List<Product> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_catalogKey);
    if (raw == null) {
      _persistList(prefs, seedProducts);
      return seedProducts;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Product.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return seedProducts;
    }
  }

  void _persistList(SharedPreferences prefs, List<Product> products) {
    prefs.setString(
      _catalogKey,
      jsonEncode(products.map((product) => product.toJson()).toList()),
    );
  }

  void _persist() {
    _persistList(ref.read(sharedPreferencesProvider), state);
  }

  Product? byId(String id) {
    for (final product in state) {
      if (product.id == id) return product;
    }
    return null;
  }

  List<Product> byStore(String storeId) =>
      state.where((product) => product.storeId == storeId).toList();

  void add(Product product) {
    state = [product, ...state];
    _persist();
  }

  void update(Product product) {
    state = [
      for (final item in state)
        if (item.id == product.id) product else item,
    ];
    _persist();
  }

  void remove(String id) {
    state = state.where((product) => product.id != id).toList();
    _persist();
  }

  void setStock(String id, int stock) {
    update(
      state
          .firstWhere(
            (product) => product.id == id,
            orElse: () => throw StateError('Produto $id não encontrado'),
          )
          .copyWith(stock: math.max(0, stock)),
    );
  }

  void adjustStock(String id, int delta) {
    final product = byId(id);
    if (product == null) return;
    setStock(id, product.stock + delta);
  }

  void setPaused(String id, bool paused) {
    final product = byId(id);
    if (product == null) return;
    update(product.copyWith(paused: paused));
  }
}

final catalogProductsProvider =
    NotifierProvider<CatalogController, List<Product>>(CatalogController.new);

const _storesKey = 'rizz.stores.v1';

/// The marketplace storefronts: the seeded partners plus every store created
/// on this device. Kept separate from the catalogue so a store can exist (and
/// be edited) before its first product.
class StoresController extends Notifier<List<Store>> {
  @override
  List<Store> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_storesKey);
    if (raw == null) {
      _persistList(prefs, seedStores);
      return seedStores;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Store.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return seedStores;
    }
  }

  void _persistList(SharedPreferences prefs, List<Store> stores) {
    prefs.setString(
      _storesKey,
      jsonEncode(stores.map((store) => store.toJson()).toList()),
    );
  }

  void _persist() {
    _persistList(ref.read(sharedPreferencesProvider), state);
  }

  Store? byId(String id) {
    for (final store in state) {
      if (store.id == id) return store;
    }
    return null;
  }

  void add(Store store) {
    state = [...state, store];
    _persist();
  }

  void update(Store store) {
    state = [
      for (final item in state)
        if (item.id == store.id) store else item,
    ];
    _persist();
  }
}

final storesProvider = NotifierProvider<StoresController, List<Store>>(
  StoresController.new,
);

final catalogProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(
    products: ref.watch(catalogProductsProvider),
    stores: ref.watch(storesProvider),
  ),
);

const _cartKey = 'rizz.cart.v1';
const _favoritesKey = 'rizz.favorites.v1';
const _ordersKey = 'rizz.orders.v2';
const _addressesKey = 'rizz.addresses.v1';
const _profileKey = 'rizz.profile.v1';
const _followedStoresKey = 'rizz.followed_stores.v1';
const _notificationsKey = 'rizz.notifications.v3';
const _settingsKey = 'rizz.settings.v1';
const _walletKey = 'rizz.wallet.v1';
const _catalogKey = 'rizz.catalog.v2';

/* -------------------------------------------------------------------------- */
/*                                   CART                                     */
/* -------------------------------------------------------------------------- */

class CartController extends Notifier<CartState> {
  @override
  CartState build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_cartKey);
    if (raw == null) return const CartState();
    try {
      return CartState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const CartState();
    }
  }

  void _persist() {
    ref
        .read(sharedPreferencesProvider)
        .setString(_cartKey, jsonEncode(state.toJson()));
  }

  void add(
    Product product,
    Store store, {
    String size = '',
    String color = '',
    int quantity = 1,
  }) {
    addSnapshot(
      CartLine(
        productId: product.id,
        name: product.name,
        image: product.image,
        storeId: store.id,
        storeName: store.name,
        size: size,
        color: color,
        unitPrice: product.price,
        quantity: quantity,
        deliveryFee: store.deliveryFee,
      ),
    );
  }

  /// Maximum units a line can hold: the product stock, capped at 10 per
  /// checkout. Reading the catalogue here keeps the cart honest
  /// even if the seller lowers stock while someone is shopping.
  int _stockLimit(String productId) {
    final products = ref.read(catalogProductsProvider);
    for (final product in products) {
      if (product.id == productId) {
        return math.min(10, math.max(1, product.stock));
      }
    }
    return 10;
  }

  void addSnapshot(CartLine line) {
    final index = state.lines.indexWhere(
      (item) =>
          item.productId == line.productId &&
          item.size == line.size &&
          item.color == line.color,
    );
    final limit = _stockLimit(line.productId);
    final updated = [...state.lines];
    if (index >= 0) {
      final current = updated[index];
      updated[index] = current.copyWith(
        quantity: math.min(limit, current.quantity + line.quantity),
      );
    } else {
      updated.add(line.copyWith(quantity: math.min(limit, line.quantity)));
    }
    state = state.copyWith(lines: updated);
    _persist();
  }

  void updateQuantity(
    String productId,
    String size,
    String color,
    int quantity,
  ) {
    final index = state.lines.indexWhere(
      (item) =>
          item.productId == productId &&
          item.size == size &&
          item.color == color,
    );
    if (index < 0) return;
    final updated = [...state.lines];
    if (quantity <= 0) {
      updated.removeAt(index);
    } else {
      updated[index] = updated[index].copyWith(
        quantity: math.min(_stockLimit(productId), quantity),
      );
    }
    state = state.copyWith(lines: updated);
    _persist();
  }

  void increment(CartLine line) =>
      updateQuantity(line.productId, line.size, line.color, line.quantity + 1);

  void decrement(CartLine line) =>
      updateQuantity(line.productId, line.size, line.color, line.quantity - 1);

  void remove(CartLine line) =>
      updateQuantity(line.productId, line.size, line.color, 0);

  void clear() {
    state = const CartState();
    _persist();
  }

  CouponApplyResult applyCoupon(String rawCode) {
    final code = rawCode.trim().toUpperCase();
    if (code.isEmpty) {
      return const CouponApplyResult(false, 'Escreve um código de cupão.');
    }
    // Makes sure seller campaigns are loaded into the shared catalogue.
    ref.read(sellerPromotionsProvider);
    final coupon = couponCatalog[code];
    if (coupon == null) {
      return const CouponApplyResult(false, 'Cupão inválido ou expirado.');
    }
    if (state.subtotal < coupon.minSubtotal) {
      return CouponApplyResult(
        false,
        'Este cupão exige um subtotal de ${formatKzForCoupon(coupon.minSubtotal)}.',
      );
    }
    state = state.copyWith(couponCode: code);
    _persist();
    return CouponApplyResult(true, 'Cupão $code aplicado.');
  }

  void removeCoupon() {
    state = state.copyWith(clearCoupon: true);
    _persist();
  }
}

String formatKzForCoupon(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '$buffer Kz';
}

class CouponApplyResult {
  const CouponApplyResult(this.success, this.message);

  final bool success;
  final String message;
}

final cartProvider = NotifierProvider<CartController, CartState>(
  CartController.new,
);

/* -------------------------------------------------------------------------- */
/*                                 FAVORITES                                  */
/* -------------------------------------------------------------------------- */

class FavoritesController extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getStringList(_favoritesKey);
    if (raw == null) {
      final seeded = seedFavorites.toSet();
      prefs.setStringList(_favoritesKey, seeded.toList());
      return seeded;
    }
    return raw.toSet();
  }

  void _persist() {
    ref
        .read(sharedPreferencesProvider)
        .setStringList(_favoritesKey, state.toList());
  }

  bool contains(String productId) => state.contains(productId);

  bool toggle(String productId) {
    final updated = {...state};
    final added = !updated.contains(productId);
    if (added) {
      updated.add(productId);
    } else {
      updated.remove(productId);
    }
    state = updated;
    _persist();
    return added;
  }

  void clear() {
    state = {};
    _persist();
  }
}

final favoritesProvider = NotifierProvider<FavoritesController, Set<String>>(
  FavoritesController.new,
);

/* -------------------------------------------------------------------------- */
/*                                   ORDERS                                   */
/* -------------------------------------------------------------------------- */

class OrdersController extends Notifier<List<Order>> {
  @override
  List<Order> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_ordersKey);
    if (raw == null) {
      final seeded = seedOrders();
      _persistList(prefs, seeded);
      return seeded;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Order.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return seedOrders();
    }
  }

  void _persistList(SharedPreferences prefs, List<Order> orders) {
    prefs.setString(
      _ordersKey,
      jsonEncode(orders.map((order) => order.toJson()).toList()),
    );
  }

  void _persist() {
    _persistList(ref.read(sharedPreferencesProvider), state);
  }

  void add(Order order) {
    state = [order, ...state];
    _persist();
  }

  Order? byId(String id) {
    for (final order in state) {
      if (order.id == id) return order;
    }
    return null;
  }

  void updateStatus(String id, OrderStatus status) {
    state = [
      for (final order in state)
        if (order.id == id) order.copyWith(status: status) else order,
    ];
    _persist();
  }

  /// Moves one store's part of an order forward. The buyer-facing [Order.status]
  /// is recalculated from every store, so multi-store orders only reach "A
  /// caminho" when all stores shipped and "Entregue" when all delivered.
  void updateStoreStatus(String id, String storeId, OrderStatus status) {
    final order = byId(id);
    if (order == null) return;
    final storeStatuses = {...order.storeStatuses, storeId: status};
    final overall = Order.overallStatus(storeStatuses, fallback: order.status);
    final now = DateTime.now();
    final storeName = ref.read(catalogProvider).storeById(storeId).name;
    final event = switch (status) {
      OrderStatus.processing => OrderEvent(
        title: 'Em preparação',
        subtitle: 'A $storeName está a preparar o teu pedido',
        date: now,
      ),
      OrderStatus.shipped => OrderEvent(
        title: 'A caminho',
        subtitle: 'A $storeName enviou o teu pedido',
        date: now,
      ),
      OrderStatus.delivered => OrderEvent(
        title: 'Entregue',
        subtitle: 'Recebido por ${order.address.name}',
        date: now,
      ),
      OrderStatus.cancelled => OrderEvent(
        title: 'Cancelado',
        subtitle: 'A $storeName cancelou este pedido',
        date: now,
      ),
    };
    state = [
      for (final item in state)
        if (item.id == id)
          order.copyWith(
            status: overall,
            storeStatuses: storeStatuses,
            events: [...item.events, event],
          )
        else
          item,
    ];
    _persist();

    if (status == OrderStatus.shipped ||
        status == OrderStatus.delivered ||
        status == OrderStatus.cancelled) {
      final (title, body) = switch (status) {
        OrderStatus.shipped => (
          'A tua encomenda está a caminho',
          '${order.number} · $storeName',
        ),
        OrderStatus.delivered => (
          'Encomenda entregue',
          '${order.number} chegou ao destino.',
        ),
        _ => ('Encomenda cancelada', '${order.number} · $storeName'),
      };
      ref
          .read(notificationsProvider.notifier)
          .add(
            AppNotification(
              id: 'notif-${now.microsecondsSinceEpoch}',
              title: title,
              body: body,
              date: now,
              type: AppNotificationType.order,
              audience: NotificationAudience.buyer,
              route: '/orders/$id',
            ),
          );
    }
  }
}

final ordersProvider = NotifierProvider<OrdersController, List<Order>>(
  OrdersController.new,
);

/* -------------------------------------------------------------------------- */
/*                                  ADDRESSES                                 */
/* -------------------------------------------------------------------------- */

class AddressesController extends Notifier<List<Address>> {
  @override
  List<Address> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_addressesKey);
    if (raw == null) {
      _persistList(prefs, seedAddresses);
      return seedAddresses;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => Address.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return seedAddresses;
    }
  }

  void _persistList(SharedPreferences prefs, List<Address> addresses) {
    prefs.setString(
      _addressesKey,
      jsonEncode(addresses.map((address) => address.toJson()).toList()),
    );
  }

  void _persist() {
    _persistList(ref.read(sharedPreferencesProvider), state);
  }

  Address? get defaultAddress {
    if (state.isEmpty) return null;
    return state.firstWhere(
      (address) => address.isDefault,
      orElse: () => state.first,
    );
  }

  void add(Address address) {
    final shouldBeDefault = address.isDefault || state.isEmpty;
    final updated = [
      ...state.map(
        (item) => shouldBeDefault ? item.copyWith(isDefault: false) : item,
      ),
      address.copyWith(isDefault: shouldBeDefault),
    ];
    state = updated;
    _persist();
  }

  void update(Address address) {
    state = [
      for (final item in state)
        if (item.id == address.id)
          address
        else if (address.isDefault)
          item.copyWith(isDefault: false)
        else
          item,
    ];
    _persist();
  }

  void remove(String id) {
    final wasDefault = state.any(
      (address) => address.id == id && address.isDefault,
    );
    final updated = state.where((address) => address.id != id).toList();
    if (wasDefault && updated.isNotEmpty) {
      updated[0] = updated[0].copyWith(isDefault: true);
    }
    state = updated;
    _persist();
  }

  void setDefault(String id) {
    state = [
      for (final address in state)
        address.copyWith(isDefault: address.id == id),
    ];
    _persist();
  }
}

final addressesProvider = NotifierProvider<AddressesController, List<Address>>(
  AddressesController.new,
);

/* -------------------------------------------------------------------------- */
/*                                   PROFILE                                  */
/* -------------------------------------------------------------------------- */

class ProfileController extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_profileKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        return UserProfile(
          name: decoded['name'] as String? ?? seedUserProfile.name,
          phone: decoded['phone'] as String? ?? seedUserProfile.phone,
          email: decoded['email'] as String? ?? seedUserProfile.email,
          balance:
              (decoded['balance'] as num?)?.toInt() ?? seedUserProfile.balance,
          tier: seedUserProfile.tier,
          points:
              (decoded['points'] as num?)?.toInt() ?? seedUserProfile.points,
          addresses: const [],
        );
      } catch (_) {
        // fall through to the seed profile
      }
    }
    return seedUserProfile;
  }

  void _persist() {
    ref
        .read(sharedPreferencesProvider)
        .setString(
          _profileKey,
          jsonEncode({
            'name': state.name,
            'phone': state.phone,
            'email': state.email,
            'balance': state.balance,
            'points': state.points,
          }),
        );
  }

  void update({String? name, String? phone, String? email}) {
    state = state.copyWith(name: name, phone: phone, email: email);
    _persist();
  }

  void topUp(int amount) {
    state = state.copyWith(balance: state.balance + amount);
    _persist();
  }

  void spend(int amount) {
    state = state.copyWith(balance: math.max(0, state.balance - amount));
    _persist();
  }
}

final profileProvider = NotifierProvider<ProfileController, UserProfile>(
  ProfileController.new,
);

/* -------------------------------------------------------------------------- */
/*                              FOLLOWED STORES                               */
/* -------------------------------------------------------------------------- */

class FollowedStoresController extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getStringList(_followedStoresKey);
    if (raw == null) {
      final seeded = <String>{'kula'};
      prefs.setStringList(_followedStoresKey, seeded.toList());
      return seeded;
    }
    return raw.toSet();
  }

  void _persist() {
    ref
        .read(sharedPreferencesProvider)
        .setStringList(_followedStoresKey, state.toList());
  }

  bool isFollowing(String storeId) => state.contains(storeId);

  bool toggle(String storeId) {
    final updated = {...state};
    final following = !updated.contains(storeId);
    if (following) {
      updated.add(storeId);
    } else {
      updated.remove(storeId);
    }
    state = updated;
    _persist();
    return following;
  }
}

final followedStoresProvider =
    NotifierProvider<FollowedStoresController, Set<String>>(
      FollowedStoresController.new,
    );

/* -------------------------------------------------------------------------- */
/*                               NOTIFICATIONS                                */
/* -------------------------------------------------------------------------- */

class NotificationsController extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_notificationsKey);
    if (raw == null) {
      final seeded = seedNotifications();
      _persistList(prefs, seeded);
      return seeded;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => AppNotification.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return seedNotifications();
    }
  }

  void _persistList(SharedPreferences prefs, List<AppNotification> items) {
    prefs.setString(
      _notificationsKey,
      jsonEncode(items.map((notification) => notification.toJson()).toList()),
    );
  }

  void _persist() {
    _persistList(ref.read(sharedPreferencesProvider), state);
  }

  int get unreadCount => state.where((item) => !item.read).length;

  void add(AppNotification notification) {
    if (state.any((item) => item.id == notification.id)) return;
    state = [notification, ...state];
    _persist();
  }

  void markRead(String id) {
    state = [
      for (final notification in state)
        if (notification.id == id)
          notification.copyWith(read: true)
        else
          notification,
    ];
    _persist();
  }

  void markAllRead() {
    state = [
      for (final notification in state) notification.copyWith(read: true),
    ];
    _persist();
  }
}

final notificationsProvider =
    NotifierProvider<NotificationsController, List<AppNotification>>(
      NotificationsController.new,
    );

/* -------------------------------------------------------------------------- */
/*                                   WALLET                                   */
/* -------------------------------------------------------------------------- */

class WalletController extends Notifier<List<WalletTransaction>> {
  @override
  List<WalletTransaction> build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_walletKey);
    if (raw == null) {
      final seeded = seedWalletTransactions();
      _persistList(prefs, seeded);
      return seeded;
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (item) => WalletTransaction.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      return seedWalletTransactions();
    }
  }

  void _persistList(SharedPreferences prefs, List<WalletTransaction> items) {
    prefs.setString(
      _walletKey,
      jsonEncode(items.map((transaction) => transaction.toJson()).toList()),
    );
  }

  void _persist() {
    _persistList(ref.read(sharedPreferencesProvider), state);
  }

  void addTransaction(WalletTransaction transaction) {
    state = [transaction, ...state];
    _persist();
  }

  void debit({
    required int amount,
    required String title,
    required String subtitle,
    WalletTransactionType type = WalletTransactionType.purchase,
    DateTime? date,
  }) {
    final now = date ?? DateTime.now();
    addTransaction(
      WalletTransaction(
        id: 'tx-${now.microsecondsSinceEpoch}',
        title: title,
        subtitle: subtitle,
        amount: -amount.abs(),
        date: now,
        type: type,
      ),
    );
  }
}

final walletProvider =
    NotifierProvider<WalletController, List<WalletTransaction>>(
      WalletController.new,
    );

/* -------------------------------------------------------------------------- */
/*                                 CHECKOUT                                   */
/* -------------------------------------------------------------------------- */

class CheckoutResult {
  const CheckoutResult.success(Order this.order) : error = null;

  const CheckoutResult.failure(String this.error) : order = null;

  final Order? order;
  final String? error;

  bool get ok => order != null;
}

/// Validates stock, charges the RIZZ wallet when that method is selected,
/// decrements stock, writes the order and notifies both sides. Keeping this in
/// one place means the buyer checkout and the seller dashboard always agree.
class CheckoutService {
  CheckoutService(this._ref);

  final Ref _ref;

  CheckoutResult placeOrder({
    required CartState cart,
    required Address address,
    required PaymentMethod paymentMethod,
    int expressFee = 0,
  }) {
    if (cart.isEmpty) {
      return const CheckoutResult.failure('O carrinho está vazio.');
    }

    final session = _ref.read(authProvider).session;
    final ownStoreId = session?.storeId;
    if (ownStoreId != null &&
        cart.lines.any((line) => line.storeId == ownStoreId)) {
      return const CheckoutResult.failure(
        'Não podes comprar da tua própria loja.',
      );
    }

    final requiredByProduct = <String, int>{};
    for (final line in cart.lines) {
      requiredByProduct[line.productId] =
          (requiredByProduct[line.productId] ?? 0) + line.quantity;
    }

    final catalog = _ref.read(catalogProvider);
    for (final entry in requiredByProduct.entries) {
      final product = catalog.productById(entry.key);
      if (product == null) {
        return CheckoutResult.failure(
          'Um dos artigos já não está disponível no catálogo.',
        );
      }
      if (product.paused) {
        return CheckoutResult.failure(
          '"${product.name}" está pausado pela loja.',
        );
      }
      if (product.stock <= 0) {
        return CheckoutResult.failure('"${product.name}" está esgotado.');
      }
      if (entry.value > product.stock) {
        return CheckoutResult.failure(
          '"${product.name}" só tem ${product.stock} '
          '${product.stock == 1 ? 'unidade' : 'unidades'} disponível'
          '${product.stock == 1 ? '' : 'is'}. Ajusta a quantidade.',
        );
      }
    }

    final total = cart.total + expressFee;
    if (paymentMethod == PaymentMethod.wallet &&
        _ref.read(profileProvider).balance < total) {
      return const CheckoutResult.failure(
        'Saldo insuficiente na carteira RIZZ. Carrega saldo ou escolhe outro '
        'método de pagamento.',
      );
    }

    final now = DateTime.now();
    final id = 'order-${now.microsecondsSinceEpoch}';
    final number = 'RZ-${(now.millisecondsSinceEpoch % 90000 + 10000)}';
    final storeIds = cart.storeIds;
    final order = Order(
      id: id,
      number: number,
      createdAt: now,
      items: [
        for (final line in cart.lines)
          OrderItem(
            productId: line.productId,
            name: line.name,
            image: line.image,
            storeId: line.storeId,
            storeName: line.storeName,
            size: line.size,
            color: line.color,
            unitPrice: line.unitPrice,
            quantity: line.quantity,
          ),
      ],
      subtotal: cart.subtotal,
      discount: cart.discount,
      delivery: cart.deliveryTotal + expressFee,
      total: total,
      address: address,
      paymentMethod: paymentMethod,
      status: OrderStatus.processing,
      storeStatuses: {
        for (final storeId in storeIds) storeId: OrderStatus.processing,
      },
      couponCode: cart.couponCode,
      events: [
        OrderEvent(
          title: paymentMethod == PaymentMethod.cash
              ? 'Pedido recebido'
              : 'Pagamento confirmado',
          subtitle: paymentMethod.label,
          date: now,
        ),
        OrderEvent(
          title: 'Em preparação',
          subtitle: 'As lojas estão a preparar o teu pedido',
          date: now,
        ),
      ],
    );

    final catalogController = _ref.read(catalogProductsProvider.notifier);
    for (final entry in requiredByProduct.entries) {
      catalogController.adjustStock(entry.key, -entry.value);
    }

    if (paymentMethod == PaymentMethod.wallet) {
      _ref.read(profileProvider.notifier).spend(total);
      _ref
          .read(walletProvider.notifier)
          .debit(
            amount: total,
            title: 'Compra $number',
            subtitle: order.items
                .map((item) => item.storeName)
                .toSet()
                .join(' · '),
            date: now,
          );
    }

    _ref.read(ordersProvider.notifier).add(order);

    final notifications = _ref.read(notificationsProvider.notifier);
    notifications.add(
      AppNotification(
        id: 'notif-${now.microsecondsSinceEpoch}',
        title: 'Pedido $number confirmado',
        body:
            '${order.itemCount} ${order.itemCount == 1 ? 'artigo' : 'artigos'} · '
            '${order.storeCount} ${order.storeCount == 1 ? 'loja' : 'lojas'}',
        date: now,
        type: AppNotificationType.order,
        audience: NotificationAudience.buyer,
        route: '/orders/$id',
      ),
    );

    final storeNames = {
      for (final item in order.items)
        if (item.storeId.isNotEmpty) item.storeId: item.storeName,
    };
    for (final storeId in storeIds) {
      final storeItems = order.items.where((item) => item.storeId == storeId);
      final storeCount = storeItems.fold(0, (sum, item) => sum + item.quantity);
      notifications.add(
        AppNotification(
          id: 'notif-seller-$storeId-${now.microsecondsSinceEpoch}',
          title: 'Novo pedido $number',
          body:
              '$storeCount ${storeCount == 1 ? 'artigo' : 'artigos'} para '
              'preparar em ${storeNames[storeId] ?? 'loja'}.',
          date: now,
          type: AppNotificationType.order,
          audience: NotificationAudience.seller,
          route: '/seller/orders/$id',
          storeId: storeId,
        ),
      );
    }

    _ref.read(cartProvider.notifier).clear();
    return CheckoutResult.success(order);
  }
}

final checkoutProvider = Provider<CheckoutService>(CheckoutService.new);

/* -------------------------------------------------------------------------- */
/*                                  SETTINGS                                  */
/* -------------------------------------------------------------------------- */

class AppSettings {
  const AppSettings({
    this.orderUpdates = true,
    this.promotions = true,
    this.emailDigest = false,
    this.biometric = false,
  });

  final bool orderUpdates;
  final bool promotions;
  final bool emailDigest;
  final bool biometric;

  AppSettings copyWith({
    bool? orderUpdates,
    bool? promotions,
    bool? emailDigest,
    bool? biometric,
  }) => AppSettings(
    orderUpdates: orderUpdates ?? this.orderUpdates,
    promotions: promotions ?? this.promotions,
    emailDigest: emailDigest ?? this.emailDigest,
    biometric: biometric ?? this.biometric,
  );

  Map<String, dynamic> toJson() => {
    'orderUpdates': orderUpdates,
    'promotions': promotions,
    'emailDigest': emailDigest,
    'biometric': biometric,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    orderUpdates: json['orderUpdates'] as bool? ?? true,
    promotions: json['promotions'] as bool? ?? true,
    emailDigest: json['emailDigest'] as bool? ?? false,
    biometric: json['biometric'] as bool? ?? false,
  );
}

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final raw = prefs.getString(_settingsKey);
    if (raw == null) return const AppSettings();
    try {
      return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const AppSettings();
    }
  }

  void _persist() {
    ref
        .read(sharedPreferencesProvider)
        .setString(_settingsKey, jsonEncode(state.toJson()));
  }

  void setOrderUpdates(bool value) {
    state = state.copyWith(orderUpdates: value);
    _persist();
  }

  void setPromotions(bool value) {
    state = state.copyWith(promotions: value);
    _persist();
  }

  void setEmailDigest(bool value) {
    state = state.copyWith(emailDigest: value);
    _persist();
  }

  void setBiometric(bool value) {
    state = state.copyWith(biometric: value);
    _persist();
  }
}

final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);
