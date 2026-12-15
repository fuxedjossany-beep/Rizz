enum CouponType { percent, fixed, freeShipping }

class Coupon {
  const Coupon({
    required this.code,
    required this.description,
    required this.type,
    this.value = 0,
    this.minSubtotal = 0,
  });

  final String code;
  final String description;
  final CouponType type;
  final int value;
  final int minSubtotal;
}

const kCoupons = <String, Coupon>{
  'RIZZ10': Coupon(
    code: 'RIZZ10',
    description: '10% de desconto na tua compra',
    type: CouponType.percent,
    value: 10,
  ),
  'BEMVINDO': Coupon(
    code: 'BEMVINDO',
    description: '5 000 Kz de desconto (mínimo 20 000 Kz)',
    type: CouponType.fixed,
    value: 5000,
    minSubtotal: 20000,
  ),
  'FRETEGRATIS': Coupon(
    code: 'FRETEGRATIS',
    description: 'Entrega gratuita em todas as lojas',
    type: CouponType.freeShipping,
  ),
};

/// Every coupon that is valid right now: the platform ones plus the active
/// campaigns created by sellers. Kept in sync by `SellerPromotionsController`
/// so the cart can price a coupon synchronously.
final Map<String, Coupon> couponCatalog = Map<String, Coupon>.of(kCoupons);

void syncSellerCoupons(Iterable<Coupon> coupons) {
  couponCatalog
    ..clear()
    ..addAll(kCoupons);
  for (final coupon in coupons) {
    couponCatalog[coupon.code] = coupon;
  }
}
