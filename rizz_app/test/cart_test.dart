import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/data/models/cart.dart';

CartLine line({
  required String productId,
  required String storeId,
  required int unitPrice,
  int quantity = 1,
  int deliveryFee = 1500,
}) => CartLine(
  productId: productId,
  name: 'Produto $productId',
  image: '',
  storeId: storeId,
  storeName: 'Loja $storeId',
  size: '40',
  color: 'Areia',
  unitPrice: unitPrice,
  quantity: quantity,
  deliveryFee: deliveryFee,
);

void main() {
  group('CartState', () {
    test('totals items and charges delivery once per store', () {
      final cart = CartState(
        lines: [
          line(productId: 'a', storeId: 'kula', unitPrice: 10000, quantity: 2),
          line(productId: 'b', storeId: 'kula', unitPrice: 5000),
          line(
            productId: 'c',
            storeId: 'miuu',
            unitPrice: 20000,
            deliveryFee: 2500,
          ),
        ],
      );

      expect(cart.itemCount, 4);
      expect(cart.subtotal, 45000);
      expect(cart.storeCount, 2);
      expect(cart.deliveryByStore, {'kula': 1500, 'miuu': 2500});
      expect(cart.deliveryTotal, 4000);
      expect(cart.total, 49000);
    });

    test('gives free delivery above 150 000 Kz per store', () {
      final cart = CartState(
        lines: [
          line(productId: 'a', storeId: 'kula', unitPrice: 160000),
          line(
            productId: 'b',
            storeId: 'miuu',
            unitPrice: 10000,
            deliveryFee: 2500,
          ),
        ],
      );

      expect(cart.deliveryByStore['kula'], 0);
      expect(cart.deliveryByStore['miuu'], 2500);
    });

    test('applies percentage coupons', () {
      final cart = CartState(
        lines: [line(productId: 'a', storeId: 'kula', unitPrice: 50000)],
        couponCode: 'RIZZ10',
      );

      expect(cart.discount, 5000);
      expect(cart.total, 46500);
    });

    test('applies fixed coupons only above the minimum subtotal', () {
      final below = CartState(
        lines: [line(productId: 'a', storeId: 'kula', unitPrice: 10000)],
        couponCode: 'BEMVINDO',
      );
      expect(below.discount, 0);

      final above = CartState(
        lines: [line(productId: 'a', storeId: 'kula', unitPrice: 25000)],
        couponCode: 'BEMVINDO',
      );
      expect(above.discount, 5000);
    });

    test('free shipping coupon removes delivery fees', () {
      final cart = CartState(
        lines: [
          line(productId: 'a', storeId: 'kula', unitPrice: 10000),
          line(
            productId: 'b',
            storeId: 'miuu',
            unitPrice: 10000,
            deliveryFee: 2500,
          ),
        ],
        couponCode: 'FRETEGRATIS',
      );

      expect(cart.freeShipping, isTrue);
      expect(cart.deliveryTotal, 0);
      expect(cart.total, 20000);
    });

    test('serialises and restores its state', () {
      final cart = CartState(
        lines: [line(productId: 'a', storeId: 'kula', unitPrice: 32500)],
        couponCode: 'RIZZ10',
      );

      final restored = CartState.fromJson(cart.toJson());
      expect(restored.lines, hasLength(1));
      expect(restored.lines.first.productId, 'a');
      expect(restored.couponCode, 'RIZZ10');
    });
  });
}
