import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/data/models/coupon.dart';
import 'package:rizz/data/seed_data.dart';

void main() {
  group('seed catalogue integrity', () {
    test('has the expected number of products with unique ids', () {
      expect(seedProducts, hasLength(20));
      final ids = seedProducts.map((product) => product.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
    });

    test('every product references a known store and category', () {
      final storeIds = seedStores.map((store) => store.id).toSet();
      final categoryIds = kCategories.map((category) => category.id).toSet();

      for (final product in seedProducts) {
        expect(
          storeIds,
          contains(product.storeId),
          reason: '${product.id} points at unknown store ${product.storeId}',
        );
        expect(
          categoryIds,
          contains(product.category),
          reason: '${product.id} has unknown category ${product.category}',
        );
        expect(product.price, greaterThan(0));
        expect(product.images, isNotEmpty);
      }
    });

    test('every referenced image asset exists on disk', () {
      final missing = <String>[];
      for (final product in seedProducts) {
        for (final asset in product.images) {
          if (!File(asset).existsSync()) missing.add(asset);
        }
      }
      for (final store in seedStores) {
        if (!File(store.coverAsset).existsSync()) missing.add(store.coverAsset);
      }
      expect(missing, isEmpty, reason: 'Missing assets: $missing');
    });

    test('seeded favourites all point at real products', () {
      final productIds = seedProducts.map((product) => product.id).toSet();
      expect(productIds.containsAll(seedFavorites), isTrue);
    });
  });

  group('seed orders', () {
    test('have unique ids and valid totals', () {
      final orders = seedOrders();
      expect(orders, isNotEmpty);
      expect(orders.map((order) => order.id).toSet(), hasLength(orders.length));
      expect(
        orders.map((order) => order.number).toSet(),
        hasLength(orders.length),
      );

      for (final order in orders) {
        expect(order.items, isNotEmpty);
        expect(order.total, greaterThanOrEqualTo(0));
        expect(order.subtotal, greaterThanOrEqualTo(order.discount));
        expect(order.createdAt.year, greaterThan(2000));
      }
    });

    test('reference products that exist in the catalogue', () {
      final productIds = seedProducts.map((product) => product.id).toSet();
      for (final order in seedOrders()) {
        for (final item in order.items) {
          expect(
            productIds,
            contains(item.productId),
            reason: '${order.number} references ${item.productId}',
          );
        }
      }
    });
  });

  group('coupons', () {
    test('are keyed by their own code', () {
      expect(kCoupons, isNotEmpty);
      kCoupons.forEach((key, coupon) {
        expect(key, coupon.code);
      });
      expect(kCoupons.keys, containsAll(['RIZZ10', 'BEMVINDO', 'FRETEGRATIS']));
    });
  });
}
