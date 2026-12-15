import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/coupon.dart';
import 'preferences.dart';

/// Seller-side delivery and promotion settings. Both are stored per store so a
/// person who owns more than one storefront never mixes their rules.

const _shippingKey = 'rizz.seller.shipping.v1';
const _promotionsKey = 'rizz.seller.promotions.v1';

/* -------------------------------------------------------------------------- */
/*                                  SHIPPING                                  */
/* -------------------------------------------------------------------------- */

@immutable
class ShippingZone {
  const ShippingZone({
    required this.name,
    required this.fee,
    required this.days,
  });

  final String name;
  final int fee;
  final int days;

  ShippingZone copyWith({String? name, int? fee, int? days}) => ShippingZone(
    name: name ?? this.name,
    fee: fee ?? this.fee,
    days: days ?? this.days,
  );

  Map<String, dynamic> toJson() => {'name': name, 'fee': fee, 'days': days};

  factory ShippingZone.fromJson(Map<String, dynamic> json) => ShippingZone(
    name: json['name'] as String? ?? '',
    fee: (json['fee'] as num?)?.toInt() ?? 0,
    days: (json['days'] as num?)?.toInt() ?? 1,
  );
}

@immutable
class ShippingSettings {
  const ShippingSettings({
    this.freeOver = 0,
    this.pickup = true,
    this.zones = const [],
  });

  /// Subtotal from which delivery is free. Zero disables free delivery.
  final int freeOver;

  /// Whether buyers can collect the order at the store.
  final bool pickup;

  final List<ShippingZone> zones;

  bool get hasFreeDelivery => freeOver > 0;

  ShippingSettings copyWith({
    int? freeOver,
    bool? pickup,
    List<ShippingZone>? zones,
  }) => ShippingSettings(
    freeOver: freeOver ?? this.freeOver,
    pickup: pickup ?? this.pickup,
    zones: zones ?? this.zones,
  );

  Map<String, dynamic> toJson() => {
    'freeOver': freeOver,
    'pickup': pickup,
    'zones': zones.map((zone) => zone.toJson()).toList(),
  };

  factory ShippingSettings.fromJson(Map<String, dynamic> json) =>
      ShippingSettings(
        freeOver: (json['freeOver'] as num?)?.toInt() ?? 0,
        pickup: json['pickup'] as bool? ?? true,
        zones: (json['zones'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ShippingZone.fromJson)
            .toList(),
      );
}

class ShippingSettingsController
    extends Notifier<Map<String, ShippingSettings>> {
  @override
  Map<String, ShippingSettings> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_shippingKey);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (storeId, value) => MapEntry(
          storeId,
          ShippingSettings.fromJson(value as Map<String, dynamic>),
        ),
      );
    } catch (_) {
      return {};
    }
  }

  ShippingSettings forStore(String? storeId) =>
      state[storeId] ?? const ShippingSettings();

  void save(String storeId, ShippingSettings settings) {
    state = {...state, storeId: settings};
    ref
        .read(sharedPreferencesProvider)
        .setString(
          _shippingKey,
          jsonEncode(state.map((id, value) => MapEntry(id, value.toJson()))),
        );
  }
}

final shippingSettingsProvider =
    NotifierProvider<ShippingSettingsController, Map<String, ShippingSettings>>(
      ShippingSettingsController.new,
    );

/* -------------------------------------------------------------------------- */
/*                                PROMOTIONS                                  */
/* -------------------------------------------------------------------------- */

@immutable
class SellerPromotion {
  const SellerPromotion({
    required this.id,
    required this.storeId,
    required this.code,
    required this.description,
    required this.type,
    this.value = 0,
    this.minSubtotal = 0,
    this.active = true,
  });

  final String id;
  final String storeId;
  final String code;
  final String description;
  final CouponType type;
  final int value;
  final int minSubtotal;
  final bool active;

  Coupon toCoupon() => Coupon(
    code: code,
    description: description,
    type: type,
    value: value,
    minSubtotal: minSubtotal,
  );

  SellerPromotion copyWith({bool? active}) => SellerPromotion(
    id: id,
    storeId: storeId,
    code: code,
    description: description,
    type: type,
    value: value,
    minSubtotal: minSubtotal,
    active: active ?? this.active,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'storeId': storeId,
    'code': code,
    'description': description,
    'type': type.name,
    'value': value,
    'minSubtotal': minSubtotal,
    'active': active,
  };

  factory SellerPromotion.fromJson(Map<String, dynamic> json) =>
      SellerPromotion(
        id: json['id'] as String? ?? '',
        storeId: json['storeId'] as String? ?? '',
        code: json['code'] as String? ?? '',
        description: json['description'] as String? ?? '',
        type: CouponType.values.firstWhere(
          (type) => type.name == json['type'],
          orElse: () => CouponType.percent,
        ),
        value: (json['value'] as num?)?.toInt() ?? 0,
        minSubtotal: (json['minSubtotal'] as num?)?.toInt() ?? 0,
        active: json['active'] as bool? ?? true,
      );
}

class SellerPromotionsController extends Notifier<List<SellerPromotion>> {
  @override
  List<SellerPromotion> build() {
    final raw = ref.watch(sharedPreferencesProvider).getString(_promotionsKey);
    if (raw == null) {
      syncSellerCoupons(const []);
      return const [];
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final promotions = decoded
          .whereType<Map<String, dynamic>>()
          .map(SellerPromotion.fromJson)
          .where((promotion) => promotion.code.isNotEmpty)
          .toList();
      _syncCatalog(promotions);
      return promotions;
    } catch (_) {
      syncSellerCoupons(const []);
      return const [];
    }
  }

  void _syncCatalog(Iterable<SellerPromotion> promotions) {
    syncSellerCoupons(
      promotions
          .where((promotion) => promotion.active)
          .map((promotion) => promotion.toCoupon()),
    );
  }

  void _persist() {
    ref
        .read(sharedPreferencesProvider)
        .setString(
          _promotionsKey,
          jsonEncode(state.map((promotion) => promotion.toJson()).toList()),
        );
    _syncCatalog(state);
  }

  List<SellerPromotion> forStore(String? storeId) => storeId == null
      ? const []
      : state.where((promotion) => promotion.storeId == storeId).toList();

  /// A code already used by the platform or by another store cannot be reused.
  bool codeTaken(String code, {String? ignoreId}) {
    final clean = code.trim().toUpperCase();
    if (kCoupons.containsKey(clean)) return true;
    return state.any(
      (promotion) => promotion.code == clean && promotion.id != ignoreId,
    );
  }

  /// The active promotion behind a code, if any. Used by the cart so seller
  /// campaigns really work at checkout.
  Coupon? couponFor(String code) {
    final clean = code.trim().toUpperCase();
    for (final promotion in state) {
      if (promotion.active && promotion.code == clean) {
        return promotion.toCoupon();
      }
    }
    return null;
  }

  bool add({
    required String storeId,
    required String code,
    required String description,
    required CouponType type,
    int value = 0,
    int minSubtotal = 0,
  }) {
    final clean = code.trim().toUpperCase();
    if (clean.length < 3 || codeTaken(clean)) return false;
    final promotion = SellerPromotion(
      id: 'promo-${DateTime.now().microsecondsSinceEpoch}',
      storeId: storeId,
      code: clean,
      description: description.trim(),
      type: type,
      value: value,
      minSubtotal: minSubtotal,
    );
    state = [...state, promotion];
    _persist();
    return true;
  }

  void toggle(String id) {
    state = [
      for (final promotion in state)
        promotion.id == id
            ? promotion.copyWith(active: !promotion.active)
            : promotion,
    ];
    _persist();
  }

  void remove(String id) {
    state = state.where((promotion) => promotion.id != id).toList();
    _persist();
  }
}

final sellerPromotionsProvider =
    NotifierProvider<SellerPromotionsController, List<SellerPromotion>>(
      SellerPromotionsController.new,
    );
