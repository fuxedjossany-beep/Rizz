import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/data/models/coupon.dart';
import 'package:rizz/state/providers.dart';
import 'package:rizz/state/seller_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> makeContainer() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('shipping settings stay per store and persist', () async {
    final container = await makeContainer();
    final controller = container.read(shippingSettingsProvider.notifier);
    controller.save(
      'store-a',
      const ShippingSettings(
        freeOver: 25000,
        pickup: false,
        zones: [ShippingZone(name: 'Talatona', fee: 2000, days: 2)],
      ),
    );
    controller.save('store-b', const ShippingSettings());

    expect(controller.forStore('store-a').freeOver, 25000);
    expect(controller.forStore('store-a').zones.single.name, 'Talatona');
    expect(controller.forStore('store-b').hasFreeDelivery, isFalse);
    expect(controller.forStore('desconhecida').zones, isEmpty);

    final raw = container
        .read(sharedPreferencesProvider)
        .getString('rizz.seller.shipping.v1');
    expect(raw, contains('Talatona'));
  });

  test('a seller promotion becomes a coupon the cart accepts', () async {
    final container = await makeContainer();
    final promos = container.read(sellerPromotionsProvider.notifier);
    expect(
      promos.add(
        storeId: 'store-a',
        code: 'kota10',
        description: '10% de desconto',
        type: CouponType.percent,
        value: 10,
      ),
      isTrue,
    );
    expect(
      promos.add(
        storeId: 'store-a',
        code: 'KOTA10',
        description: 'duplicado',
        type: CouponType.percent,
        value: 5,
      ),
      isFalse,
    );
    expect(
      promos.add(
        storeId: 'store-a',
        code: 'RIZZ10',
        description: 'código da plataforma',
        type: CouponType.percent,
        value: 5,
      ),
      isFalse,
    );
    expect(promos.forStore('store-a').single.code, 'KOTA10');

    final product = container.read(catalogProductsProvider).first;
    final store = container
        .read(storesProvider)
        .firstWhere((item) => item.id == product.storeId);
    final cart = container.read(cartProvider.notifier);
    cart.add(product, store);

    final result = cart.applyCoupon('KOTA10');
    expect(result.success, isTrue);
    expect(container.read(cartProvider).coupon?.value, 10);
    expect(container.read(cartProvider).discount, greaterThan(0));

    // Pausing the campaign disables the code everywhere.
    final id = container.read(sellerPromotionsProvider).single.id;
    promos.toggle(id);
    expect(container.read(sellerPromotionsProvider).single.active, isFalse);
    expect(couponCatalog.containsKey('KOTA10'), isFalse);
  });
}
