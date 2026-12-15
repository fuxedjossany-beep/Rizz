import 'models/order.dart';

enum SellerOrderStatus { aPreparar, emEmbalagem, aCaminho, entregue, cancelado }

extension SellerOrderStatusLabel on SellerOrderStatus {
  String get label => switch (this) {
    SellerOrderStatus.aPreparar => 'A preparar',
    SellerOrderStatus.emEmbalagem => 'Em embalagem',
    SellerOrderStatus.aCaminho => 'A caminho',
    SellerOrderStatus.entregue => 'Entregue',
    SellerOrderStatus.cancelado => 'Cancelado',
  };

  bool get isPreparing =>
      this == SellerOrderStatus.aPreparar ||
      this == SellerOrderStatus.emEmbalagem;

  bool get isFinal =>
      this == SellerOrderStatus.entregue || this == SellerOrderStatus.cancelado;

  OrderStatus? get nextOrderStatus => switch (this) {
    SellerOrderStatus.aPreparar ||
    SellerOrderStatus.emEmbalagem => OrderStatus.shipped,
    SellerOrderStatus.aCaminho => OrderStatus.delivered,
    SellerOrderStatus.entregue || SellerOrderStatus.cancelado => null,
  };
}

SellerOrderStatus sellerStatusFromOrder(OrderStatus status) => switch (status) {
  OrderStatus.processing => SellerOrderStatus.aPreparar,
  OrderStatus.shipped => SellerOrderStatus.aCaminho,
  OrderStatus.delivered => SellerOrderStatus.entregue,
  OrderStatus.cancelled => SellerOrderStatus.cancelado,
};

class SellerOrderItem {
  const SellerOrderItem({
    required this.name,
    required this.variant,
    required this.image,
    required this.quantity,
    required this.unitPrice,
  });

  final String name;
  final String variant;
  final String image;
  final int quantity;
  final int unitPrice;

  int get total => unitPrice * quantity;

  factory SellerOrderItem.fromOrderItem(OrderItem item) => SellerOrderItem(
    name: item.name,
    variant: item.variantLabel.isEmpty ? 'Tamanho único' : item.variantLabel,
    image: item.image,
    quantity: item.quantity,
    unitPrice: item.unitPrice,
  );
}

/// The seller's view of a buyer [Order]. It is derived from the same order the
/// buyer sees, filtered to this store, so nothing can drift between the two
/// sides of the marketplace.
class SellerOrder {
  const SellerOrder({
    required this.id,
    required this.number,
    required this.customerName,
    required this.customerPhone,
    required this.neighbourhood,
    required this.city,
    required this.addressLine,
    required this.receivedLabel,
    required this.status,
    required this.items,
    required this.paymentMethod,
    required this.createdAt,
    this.deliveryFee = 1500,
  });

  final String id;
  final String number;
  final String customerName;
  final String customerPhone;
  final String neighbourhood;
  final String city;
  final String addressLine;
  final String receivedLabel;
  final SellerOrderStatus status;
  final List<SellerOrderItem> items;
  final PaymentMethod paymentMethod;
  final DateTime createdAt;
  final int deliveryFee;

  int get subtotal => items.fold(0, (sum, item) => sum + item.total);

  int get total => subtotal + deliveryFee;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  String get itemLabel => itemCount == 1 ? '1 artigo' : '$itemCount artigos';

  factory SellerOrder.fromOrder(
    Order order, {
    required String storeId,
    required String storeName,
  }) {
    final items = order.items
        .where(
          (item) =>
              item.storeId == storeId ||
              (item.storeId.isEmpty && item.storeName == storeName),
        )
        .map(SellerOrderItem.fromOrderItem)
        .toList();
    final storeCount = order.storeCount == 0 ? 1 : order.storeCount;
    return SellerOrder(
      id: order.id,
      number: order.number,
      customerName: order.address.name,
      customerPhone: order.address.phone,
      neighbourhood: order.address.neighborhood,
      city: order.address.city,
      addressLine: order.address.street,
      receivedLabel: _receivedLabel(order.createdAt),
      status: sellerStatusFromOrder(order.statusForStore(storeId)),
      items: items,
      paymentMethod: order.paymentMethod,
      createdAt: order.createdAt,
      deliveryFee: order.delivery ~/ storeCount,
    );
  }
}

String _receivedLabel(DateTime date) {
  final now = DateTime.now();
  final time =
      '${date.hour.toString().padLeft(2, '0')}h'
      '${date.minute.toString().padLeft(2, '0')}';
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) return 'hoje, $time';
  if (difference == 1) return 'ontem, $time';
  return '${date.day}/${date.month}, $time';
}
