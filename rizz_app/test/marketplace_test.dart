import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/data/models/activity.dart';
import 'package:rizz/data/models/order.dart';
import 'package:rizz/data/models/product.dart';
import 'package:rizz/data/seller_data.dart';
import 'package:rizz/state/auth.dart';
import 'package:rizz/state/providers.dart';
import 'package:rizz/state/seller_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> makeContainer({
    Map<String, Object> initialValues = const {},
  }) async {
    SharedPreferences.setMockInitialValues(initialValues);
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    return container;
  }

  /// A returning seller whose phone is already linked to the seeded store.
  Map<String, Object> kotaAccount() => {
    'rizz.accounts.v1': jsonEncode({
      '244923000000': {'name': 'Kota', 'storeId': 'kula'},
    }),
  };

  void addUrban(ProviderContainer container, {int quantity = 1}) {
    final catalog = container.read(catalogProvider);
    container
        .read(cartProvider.notifier)
        .add(
          catalog.productById('sneaker-urban-01')!,
          catalog.storeById('kula'),
          size: '40',
          color: 'Areia',
          quantity: quantity,
        );
  }

  test('wallet checkout debits the balance and decrements stock', () async {
    final container = await makeContainer();
    container
        .read(authProvider.notifier)
        .login(phone: '+244 923 000 001', role: AuthRole.cliente);

    final balanceBefore = container.read(profileProvider).balance;
    final stockBefore = container
        .read(catalogProvider)
        .productById('sneaker-urban-01')!
        .stock;
    final transactionsBefore = container.read(walletProvider).length;

    addUrban(container, quantity: 2);
    final result = container
        .read(checkoutProvider)
        .placeOrder(
          cart: container.read(cartProvider),
          address: container.read(addressesProvider).first,
          paymentMethod: PaymentMethod.wallet,
        );

    expect(result.ok, isTrue);
    final order = result.order!;
    expect(order.total, 32500 * 2 + 1500);
    expect(order.paymentMethod, PaymentMethod.wallet);
    expect(order.storeStatuses['kula'], OrderStatus.processing);

    expect(
      container.read(profileProvider).balance,
      balanceBefore - order.total,
    );
    expect(
      container.read(catalogProvider).productById('sneaker-urban-01')!.stock,
      stockBefore - 2,
    );
    expect(container.read(cartProvider).isEmpty, isTrue);
    expect(container.read(ordersProvider).first.id, order.id);

    final wallet = container.read(walletProvider);
    expect(wallet.length, transactionsBefore + 1);
    expect(wallet.first.amount, -order.total);
    expect(wallet.first.type, WalletTransactionType.purchase);
  });

  test('checkout rejects quantities above the current stock', () async {
    final container = await makeContainer();
    container
        .read(authProvider.notifier)
        .login(phone: '+244 923 000 001', role: AuthRole.cliente);

    addUrban(container, quantity: 2);
    container
        .read(catalogProductsProvider.notifier)
        .setStock('sneaker-urban-01', 1);

    final result = container
        .read(checkoutProvider)
        .placeOrder(
          cart: container.read(cartProvider),
          address: container.read(addressesProvider).first,
          paymentMethod: PaymentMethod.multicaixaExpress,
        );

    expect(result.ok, isFalse);
    expect(result.error, contains('só tem 1'));
    expect(container.read(cartProvider).isEmpty, isFalse);
    expect(
      container.read(catalogProvider).productById('sneaker-urban-01')!.stock,
      1,
    );
  });

  test('checkout blocks the wallet when the balance is too low', () async {
    final container = await makeContainer();
    container
        .read(authProvider.notifier)
        .login(phone: '+244 923 000 001', role: AuthRole.cliente);

    container.read(profileProvider.notifier).spend(286000);
    addUrban(container);

    final result = container
        .read(checkoutProvider)
        .placeOrder(
          cart: container.read(cartProvider),
          address: container.read(addressesProvider).first,
          paymentMethod: PaymentMethod.wallet,
        );

    expect(result.ok, isFalse);
    expect(result.error, contains('Saldo insuficiente'));
    expect(container.read(profileProvider).balance, 500);
    expect(container.read(cartProvider).isEmpty, isFalse);
  });

  test(
    'seller advance updates the buyer order and notifies the buyer',
    () async {
      final container = await makeContainer(initialValues: kotaAccount());
      container
          .read(authProvider.notifier)
          .login(phone: '+244 923 000 000', role: AuthRole.vendedor);

      final target = container
          .read(sellerOrdersProvider)
          .firstWhere((order) => order.status.isPreparing);
      final notificationsBefore = container.read(notificationsProvider).length;

      final advanced = container
          .read(sellerOrdersProvider.notifier)
          .advance(target.id);
      expect(advanced, isTrue);

      final buyerOrder = container
          .read(ordersProvider.notifier)
          .byId(target.id)!;
      expect(buyerOrder.statusForStore('kula'), OrderStatus.shipped);
      expect(
        container
            .read(sellerOrdersProvider)
            .firstWhere((order) => order.id == target.id)
            .status,
        SellerOrderStatus.aCaminho,
      );

      final notifications = container.read(notificationsProvider);
      expect(notifications.length, notificationsBefore + 1);
      expect(notifications.first.audience, NotificationAudience.buyer);
      expect(notifications.first.route, '/orders/${target.id}');
    },
  );

  test(
    'a buyer order reaches the seller panel and its notifications',
    () async {
      final container = await makeContainer(initialValues: kotaAccount());
      container
          .read(authProvider.notifier)
          .login(phone: '+244 923 000 001', role: AuthRole.cliente);

      addUrban(container);
      final result = container
          .read(checkoutProvider)
          .placeOrder(
            cart: container.read(cartProvider),
            address: container.read(addressesProvider).first,
            paymentMethod: PaymentMethod.multicaixaExpress,
          );
      final order = result.order!;

      container.read(authProvider.notifier).logout();
      container
          .read(authProvider.notifier)
          .login(phone: '+244 923 000 000', role: AuthRole.vendedor);

      final sellerOrder = container
          .read(sellerOrdersProvider)
          .firstWhere((item) => item.id == order.id);
      expect(sellerOrder.number, order.number);
      expect(sellerOrder.status, SellerOrderStatus.aPreparar);

      final sellerNotifications = container
          .read(notificationsProvider)
          .where(
            (item) =>
                item.audience == NotificationAudience.seller &&
                item.storeId == 'kula',
          );
      expect(
        sellerNotifications.any(
          (item) => item.route == '/seller/orders/${order.id}',
        ),
        isTrue,
      );
    },
  );

  test('a new store starts empty and only sees its own products', () async {
    final container = await makeContainer();
    final auth = container.read(authProvider.notifier);
    auth.login(phone: '+244 923 000 001', role: AuthRole.cliente);
    auth.createStore(name: 'Atelier 44');
    final session = container.read(authProvider).session!;

    expect(container.read(sellerProductsProvider), isEmpty);
    expect(container.read(sellerOrdersProvider), isEmpty);

    container
        .read(catalogProductsProvider.notifier)
        .add(
          Product(
            id: 'prod-atelier-1',
            name: 'Bolsa Liamba',
            brand: 'Atelier 44',
            storeId: session.storeId!,
            category: 'acessorios',
            description: '',
            price: 18500,
            images: const ['data:image/jpeg;base64,AAAA'],
            rating: 0,
            reviewCount: 0,
            isNew: true,
            stock: 3,
          ),
        );

    final sellerProducts = container.read(sellerProductsProvider);
    expect(sellerProducts, hasLength(1));
    expect(sellerProducts.single.storeId, session.storeId);
    expect(
      container.read(catalogProvider).storeById(session.storeId!).name,
      'Atelier 44',
    );
    expect(container.read(catalogProvider).search('Liamba'), hasLength(1));
    expect(
      container
          .read(catalogProvider)
          .search('', storeId: 'kula')
          .every((product) => product.storeId == 'kula'),
      isTrue,
    );
  });

  test('wallet balance, stock and order survive a restart', () async {
    // Same shared preferences instance for both containers: this is what a
    // process restart looks like on device, where the store lives on disk.
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    final first = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    first
        .read(authProvider.notifier)
        .login(phone: '+244 923 000 001', role: AuthRole.cliente);

    addUrban(first);
    final result = first
        .read(checkoutProvider)
        .placeOrder(
          cart: first.read(cartProvider),
          address: first.read(addressesProvider).first,
          paymentMethod: PaymentMethod.wallet,
        );
    expect(result.ok, isTrue);

    final orderId = result.order!.id;
    final balanceAfter = first.read(profileProvider).balance;
    final stockAfter = first
        .read(catalogProvider)
        .productById('sneaker-urban-01')!
        .stock;
    final walletLength = first.read(walletProvider).length;
    first.dispose();

    final restarted = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(restarted.dispose);

    expect(
      restarted.read(ordersProvider).any((order) => order.id == orderId),
      isTrue,
    );
    expect(restarted.read(profileProvider).balance, balanceAfter);
    expect(
      restarted.read(catalogProvider).productById('sneaker-urban-01')!.stock,
      stockAfter,
    );
    expect(restarted.read(walletProvider).length, walletLength);
  });
}
