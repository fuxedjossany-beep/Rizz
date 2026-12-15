import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/state/auth.dart';
import 'package:rizz/state/providers.dart';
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

  Map<String, Object> accountWithStore(String phone, String storeId) => {
    'rizz.accounts.v1': jsonEncode({
      phone: {'name': 'Kota', 'storeId': storeId},
    }),
  };

  test('starts signed out', () async {
    final container = await makeContainer();
    final state = container.read(authProvider);
    expect(state.isSignedIn, isFalse);
    expect(state.guest, isFalse);
    expect(state.activeMode, AppMode.comprador);
  });

  test('seller login never borrows a store from the marketplace', () async {
    final container = await makeContainer();
    container
        .read(authProvider.notifier)
        .login(phone: '+244 923 000 000', role: AuthRole.vendedor);

    final state = container.read(authProvider);
    final session = state.session;
    expect(state.isSignedIn, isTrue);
    expect(session?.storeId, isNull);
    expect(session?.storeName, isNull);
    expect(session?.hasStore, isFalse);
    expect(session?.canSell, isFalse);
    expect(session?.activeMode, AppMode.comprador);
    expect(state.homeLocation, '/');
    expect(
      container.read(authProvider.notifier).switchMode(AppMode.vendedor),
      isFalse,
    );
  });

  test('a returning seller gets the store linked to their phone', () async {
    final container = await makeContainer(
      initialValues: accountWithStore('244923000000', 'kula'),
    );
    container
        .read(authProvider.notifier)
        .login(phone: '+244 923 000 000', role: AuthRole.vendedor);

    final state = container.read(authProvider);
    final session = state.session;
    expect(session?.storeId, 'kula');
    expect(session?.storeName, 'Kota Studio');
    expect(session?.storeStatus, StoreStatus.active);
    expect(session?.canSell, isTrue);
    expect(session?.activeMode, AppMode.vendedor);
    expect(state.homeLocation, '/seller');
  });

  test('client login stays in the buyer mode and cannot sell', () async {
    final container = await makeContainer();
    final controller = container.read(authProvider.notifier);
    controller.login(phone: '+244 923 000 001', role: AuthRole.cliente);

    final state = container.read(authProvider);
    expect(state.session?.storeId, isNull);
    expect(state.session?.hasStore, isFalse);
    expect(state.activeMode, AppMode.comprador);
    expect(state.homeLocation, '/');
    expect(controller.switchMode(AppMode.vendedor), isFalse);
    expect(container.read(authProvider).activeMode, AppMode.comprador);
  });

  test(
    'phone entry remembers the method and reopens the same account',
    () async {
      final container = await makeContainer();
      final controller = container.read(authProvider.notifier);
      controller.enterWithPhone(phone: '+244 923 000 001');

      expect(container.read(authProvider).isSignedIn, isTrue);
      expect(controller.lastMethod, AuthMethod.phone);
      expect(controller.lastPhone, '+244 923 000 001');

      controller.logout();
      controller.enterWithProvider(AuthMethod.google);
      expect(container.read(authProvider).session?.phone, '+244 923 000 001');
      expect(container.read(authProvider).session?.method, AuthMethod.google);
      expect(controller.lastMethod, AuthMethod.google);
    },
  );

  test('provider entry creates a local account when there is none', () async {
    final container = await makeContainer();
    final controller = container.read(authProvider.notifier);
    controller.enterWithProvider(AuthMethod.apple);

    final session = container.read(authProvider).session;
    expect(session, isNotNull);
    expect(session?.method, AuthMethod.apple);
    expect(session?.phone, isEmpty);
    expect(session?.name, 'Conta Apple');
    expect(controller.lastMethod, AuthMethod.apple);

    // It never falls back to the phone form: the account is stored under the
    // provider key and survives a logout.
    controller.logout();
    controller.enterWithProvider(AuthMethod.apple);
    expect(container.read(authProvider).session?.name, 'Conta Apple');
  });

  test('provider entry reuses the single account on the device', () async {
    final container = await makeContainer(
      initialValues: accountWithStore('244923000000', 'kula'),
    );
    final controller = container.read(authProvider.notifier);
    controller.enterWithProvider(AuthMethod.google);

    final session = container.read(authProvider).session;
    expect(session?.phone, '+244 923 000 000');
    expect(session?.storeId, 'kula');
    expect(session?.method, AuthMethod.google);
    expect(controller.lastMethod, AuthMethod.google);
  });

  test('guest mode allows the buyer app without a session', () async {
    final container = await makeContainer();
    container.read(authProvider.notifier).continueAsGuest();

    final state = container.read(authProvider);
    expect(state.isSignedIn, isFalse);
    expect(state.guest, isTrue);
    expect(state.activeMode, AppMode.comprador);
  });

  test('logout clears the session', () async {
    final container = await makeContainer();
    final controller = container.read(authProvider.notifier);
    controller.login(phone: '+244 923 000 001', role: AuthRole.cliente);
    expect(container.read(authProvider).isSignedIn, isTrue);

    controller.logout();
    expect(container.read(authProvider).isSignedIn, isFalse);
    expect(container.read(authProvider).guest, isFalse);
    expect(container.read(authProvider).activeMode, AppMode.comprador);
  });

  test('signup keeps the account storeless until onboarding', () async {
    final container = await makeContainer();
    container
        .read(authProvider.notifier)
        .signup(
          name: 'Kota',
          phone: '+244 923 000 000',
          role: AuthRole.vendedor,
        );

    final session = container.read(authProvider).session;
    expect(session?.name, 'Kota');
    expect(session?.storeId, isNull);
    expect(session?.canSell, isFalse);
    expect(container.read(authProvider).activeMode, AppMode.comprador);
  });

  test('creating a store activates it immediately and owns it', () async {
    final container = await makeContainer();
    final controller = container.read(authProvider.notifier);
    controller.login(phone: '+244 923 000 001', role: AuthRole.cliente);

    expect(
      controller.createStore(
        name: 'Atelier 44',
        bio: 'Peças feitas à mão.',
        location: 'Talatona, Luanda',
        coverAsset: 'data:image/jpeg;base64,AAAA',
      ),
      isTrue,
    );
    final state = container.read(authProvider);
    final session = state.session!;
    expect(session.storeName, 'Atelier 44');
    expect(session.storeId, isNotNull);
    expect(session.storeId, isNot('kula'));
    expect(session.storeStatus, StoreStatus.active);
    expect(session.canSell, isTrue);
    expect(state.activeMode, AppMode.vendedor);
    expect(state.homeLocation, '/seller');

    final stores = container.read(storesProvider);
    final store = stores.firstWhere((item) => item.id == session.storeId);
    expect(store.name, 'Atelier 44');
    expect(store.bio, 'Peças feitas à mão.');
    expect(store.location, 'Talatona, Luanda');
    expect(store.coverAsset, 'data:image/jpeg;base64,AAAA');
    expect(store.verified, isFalse);

    // The catalogue resolves the new store by its own id, never by "kula".
    final catalog = container.read(catalogProvider);
    expect(catalog.storeById(session.storeId!).name, 'Atelier 44');
    expect(catalog.storeById('desconhecida').name, 'Loja');
  });

  test('the store follows the phone across sessions', () async {
    final container = await makeContainer();
    final controller = container.read(authProvider.notifier);
    controller.login(phone: '+244 923 000 001', role: AuthRole.cliente);
    controller.createStore(name: 'Atelier 44');
    final storeId = container.read(authProvider).session!.storeId;

    controller.logout();
    controller.login(phone: '+244 923 000 001', role: AuthRole.cliente);
    final returning = container.read(authProvider).session!;
    expect(returning.storeId, storeId);
    expect(returning.storeName, 'Atelier 44');
    expect(returning.storeStatus, StoreStatus.active);
    expect(returning.activeMode, AppMode.comprador);

    controller.logout();
    controller.login(phone: '+244 923 000 002', role: AuthRole.cliente);
    expect(container.read(authProvider).session?.storeId, isNull);
  });

  test('updateStore edits the storefront without changing its id', () async {
    final container = await makeContainer();
    final controller = container.read(authProvider.notifier);
    controller.login(phone: '+244 923 000 001', role: AuthRole.cliente);
    controller.createStore(name: 'Atelier 44');
    final storeId = container.read(authProvider).session!.storeId;

    expect(
      controller.updateStore(
        name: 'Atelier 44 Studio',
        bio: 'Nova descrição',
        location: 'Miramar, Luanda',
        coverAsset: 'data:image/jpeg;base64,BBBB',
      ),
      isTrue,
    );
    final session = container.read(authProvider).session!;
    expect(session.storeId, storeId);
    expect(session.storeName, 'Atelier 44 Studio');

    final store = container
        .read(storesProvider)
        .firstWhere((item) => item.id == storeId);
    expect(store.name, 'Atelier 44 Studio');
    expect(store.bio, 'Nova descrição');
    expect(store.location, 'Miramar, Luanda');
    expect(store.coverAsset, 'data:image/jpeg;base64,BBBB');
  });

  test('switchMode toggles and persists the active mode', () async {
    final container = await makeContainer();
    final controller = container.read(authProvider.notifier);
    controller.login(phone: '+244 923 000 001', role: AuthRole.cliente);
    controller.createStore(name: 'Atelier 44');

    expect(controller.switchMode(AppMode.comprador), isTrue);
    expect(container.read(authProvider).activeMode, AppMode.comprador);
    expect(container.read(authProvider).homeLocation, '/');

    final raw = container
        .read(sharedPreferencesProvider)
        .getString('rizz.auth.v3');
    expect(raw, contains('"activeMode":"comprador"'));

    expect(controller.switchMode(AppMode.vendedor), isTrue);
    expect(container.read(authProvider).activeMode, AppMode.vendedor);
    expect(container.read(authProvider).homeLocation, '/seller');
  });

  test('legacy v2 sessions drop the shared store link', () {
    final seller = AuthSession.fromLegacyV2({
      'name': 'Kota',
      'phone': '+244 923 000 000',
      'role': 'vendedor',
      'storeName': 'Kota Studio',
    });
    expect(seller.storeId, isNull);
    expect(seller.storeStatus, StoreStatus.none);
    expect(seller.activeMode, AppMode.comprador);
    expect(seller.homeLocation, '/');

    final client = AuthSession.fromLegacyV2({
      'name': 'Isabel',
      'phone': '+244 923 000 000',
      'role': 'cliente',
    });
    expect(client.storeId, isNull);
    expect(client.storeStatus, StoreStatus.none);
    expect(client.activeMode, AppMode.comprador);

    final state = AuthState.fromLegacyV2({'session': null, 'guest': true});
    expect(state.guest, isTrue);
    expect(state.isSignedIn, isFalse);
  });
}
