import 'dart:math' as math;

import 'coupon.dart';

class CartLine {
  const CartLine({
    required this.productId,
    required this.name,
    required this.image,
    required this.storeId,
    required this.storeName,
    required this.size,
    required this.color,
    required this.unitPrice,
    required this.quantity,
    required this.deliveryFee,
  });

  final String productId;
  final String name;
  final String image;
  final String storeId;
  final String storeName;
  final String size;
  final String color;
  final int unitPrice;
  final int quantity;
  final int deliveryFee;

  int get total => unitPrice * quantity;

  String get variantLabel {
    final parts = <String>[
      if (color.isNotEmpty) color,
      if (size.isNotEmpty) 'Tamanho $size',
    ];
    return parts.join(' · ');
  }

  CartLine copyWith({int? quantity}) => CartLine(
    productId: productId,
    name: name,
    image: image,
    storeId: storeId,
    storeName: storeName,
    size: size,
    color: color,
    unitPrice: unitPrice,
    quantity: quantity ?? this.quantity,
    deliveryFee: deliveryFee,
  );

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'name': name,
    'image': image,
    'storeId': storeId,
    'storeName': storeName,
    'size': size,
    'color': color,
    'unitPrice': unitPrice,
    'quantity': quantity,
    'deliveryFee': deliveryFee,
  };

  factory CartLine.fromJson(Map<String, dynamic> json) => CartLine(
    productId: json['productId'] as String,
    name: json['name'] as String,
    image: json['image'] as String? ?? '',
    storeId: json['storeId'] as String? ?? '',
    storeName: json['storeName'] as String? ?? '',
    size: json['size'] as String? ?? '',
    color: json['color'] as String? ?? '',
    unitPrice: (json['unitPrice'] as num).toInt(),
    quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    deliveryFee: (json['deliveryFee'] as num?)?.toInt() ?? 0,
  );
}

class CartState {
  const CartState({this.lines = const [], this.couponCode});

  final List<CartLine> lines;
  final String? couponCode;

  bool get isEmpty => lines.isEmpty;

  bool get isNotEmpty => lines.isNotEmpty;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  int get subtotal => lines.fold(0, (sum, line) => sum + line.total);

  Coupon? get coupon => couponCode == null ? null : couponCatalog[couponCode];

  int get discount {
    final active = coupon;
    if (active == null || subtotal < active.minSubtotal) return 0;
    return switch (active.type) {
      CouponType.percent => (subtotal * active.value / 100).round(),
      CouponType.fixed => math.min(active.value, subtotal),
      CouponType.freeShipping => 0,
    };
  }

  bool get freeShipping => coupon?.type == CouponType.freeShipping;

  /// Delivery is charged once per store. Stores with a subtotal above
  /// 150 000 Kz ship for free, and the FRETEGRATIS coupon removes all fees.
  Map<String, int> get deliveryByStore {
    final grouped = <String, int>{};
    final fees = <String, int>{};
    for (final line in lines) {
      grouped[line.storeId] = (grouped[line.storeId] ?? 0) + line.total;
      fees[line.storeId] = line.deliveryFee;
    }
    return {
      for (final entry in grouped.entries)
        entry.key: freeShipping || entry.value >= 150000
            ? 0
            : (fees[entry.key] ?? 0),
    };
  }

  int get deliveryTotal =>
      deliveryByStore.values.fold(0, (sum, fee) => sum + fee);

  int get total => math.max(0, subtotal - discount) + deliveryTotal;

  int get storeCount => lines.map((line) => line.storeId).toSet().length;

  List<CartLine> linesForStore(String storeId) =>
      lines.where((line) => line.storeId == storeId).toList();

  List<String> get storeIds =>
      lines.map((line) => line.storeId).toSet().toList();

  CartState copyWith({
    List<CartLine>? lines,
    String? couponCode,
    bool clearCoupon = false,
  }) => CartState(
    lines: lines ?? this.lines,
    couponCode: clearCoupon ? null : (couponCode ?? this.couponCode),
  );

  Map<String, dynamic> toJson() => {
    'lines': lines.map((line) => line.toJson()).toList(),
    'couponCode': couponCode,
  };

  factory CartState.fromJson(Map<String, dynamic> json) => CartState(
    lines: (json['lines'] as List<dynamic>? ?? const [])
        .map((item) => CartLine.fromJson(item as Map<String, dynamic>))
        .toList(),
    couponCode: json['couponCode'] as String?,
  );
}
