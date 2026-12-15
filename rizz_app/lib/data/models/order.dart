import 'address.dart';

enum OrderStatus { processing, shipped, delivered, cancelled }

extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
    OrderStatus.processing => 'Em processamento',
    OrderStatus.shipped => 'A caminho',
    OrderStatus.delivered => 'Entregue',
    OrderStatus.cancelled => 'Cancelado',
  };

  String get shortLabel => switch (this) {
    OrderStatus.processing => 'Em preparação',
    OrderStatus.shipped => 'A caminho',
    OrderStatus.delivered => 'Entregue',
    OrderStatus.cancelled => 'Cancelado',
  };

  bool get isFinal =>
      this == OrderStatus.delivered || this == OrderStatus.cancelled;

  OrderStatus? get next => switch (this) {
    OrderStatus.processing => OrderStatus.shipped,
    OrderStatus.shipped => OrderStatus.delivered,
    OrderStatus.delivered || OrderStatus.cancelled => null,
  };
}

enum PaymentMethod { multicaixaExpress, reference, cash, wallet }

extension PaymentMethodLabel on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.multicaixaExpress => 'Multicaixa Express',
    PaymentMethod.reference => 'Referência Multicaixa',
    PaymentMethod.cash => 'Pagar na entrega',
    PaymentMethod.wallet => 'Saldo RIZZ',
  };

  String get description => switch (this) {
    PaymentMethod.multicaixaExpress => 'Autoriza o pagamento na tua aplicação',
    PaymentMethod.reference => 'Paga por referência',
    PaymentMethod.cash => 'Pagas ao estafeta, em dinheiro',
    PaymentMethod.wallet => 'Usa o saldo disponível na tua carteira',
  };

  String get id => name;

  static PaymentMethod fromId(String id) => PaymentMethod.values.firstWhere(
    (method) => method.name == id,
    orElse: () => PaymentMethod.multicaixaExpress,
  );
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.name,
    required this.image,
    required this.storeName,
    required this.size,
    required this.color,
    required this.unitPrice,
    required this.quantity,
    this.storeId = '',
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

  int get total => unitPrice * quantity;

  String get variantLabel {
    final parts = <String>[
      if (color.isNotEmpty) color,
      if (size.isNotEmpty) 'Tamanho $size',
    ];
    return parts.join(' · ');
  }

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
  };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    productId: json['productId'] as String,
    name: json['name'] as String,
    image: json['image'] as String? ?? '',
    storeId: json['storeId'] as String? ?? '',
    storeName: json['storeName'] as String? ?? '',
    size: json['size'] as String? ?? '',
    color: json['color'] as String? ?? '',
    unitPrice: (json['unitPrice'] as num).toInt(),
    quantity: (json['quantity'] as num?)?.toInt() ?? 1,
  );
}

class OrderEvent {
  const OrderEvent({
    required this.title,
    required this.subtitle,
    required this.date,
    this.done = true,
  });

  final String title;
  final String subtitle;
  final DateTime date;
  final bool done;

  Map<String, dynamic> toJson() => {
    'title': title,
    'subtitle': subtitle,
    'date': date.toIso8601String(),
    'done': done,
  };

  factory OrderEvent.fromJson(Map<String, dynamic> json) => OrderEvent(
    title: json['title'] as String,
    subtitle: json['subtitle'] as String? ?? '',
    date: DateTime.parse(json['date'] as String),
    done: json['done'] as bool? ?? true,
  );
}

class Order {
  const Order({
    required this.id,
    required this.number,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.delivery,
    required this.total,
    required this.address,
    required this.paymentMethod,
    required this.status,
    required this.events,
    this.discount = 0,
    this.couponCode,
    this.storeStatuses = const {},
  });

  final String id;
  final String number;
  final DateTime createdAt;
  final List<OrderItem> items;
  final int subtotal;
  final int discount;
  final int delivery;
  final int total;
  final Address address;
  final PaymentMethod paymentMethod;

  /// Overall status shown to the buyer.
  final OrderStatus status;
  final List<OrderEvent> events;
  final String? couponCode;

  /// Per-store fulfilment status. A multi-store order moves forward one store
  /// at a time, while [status] always reflects the slowest store.
  final Map<String, OrderStatus> storeStatuses;

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  int get storeCount => items
      .map((item) => item.storeId.isNotEmpty ? item.storeId : item.storeName)
      .toSet()
      .length;

  String get itemSummary =>
      '$itemCount ${itemCount == 1 ? 'artigo' : 'artigos'} · $storeCount ${storeCount == 1 ? 'loja' : 'lojas'}';

  OrderStatus statusForStore(String storeId) =>
      storeStatuses[storeId] ?? status;

  List<OrderItem> itemsForStore(String storeId) =>
      items.where((item) => item.storeId == storeId).toList();

  static OrderStatus overallStatus(
    Map<String, OrderStatus> statuses, {
    OrderStatus fallback = OrderStatus.processing,
  }) {
    if (statuses.isEmpty) return fallback;
    final values = statuses.values.toList();
    if (values.every((status) => status == OrderStatus.delivered)) {
      return OrderStatus.delivered;
    }
    if (values.every(
      (status) =>
          status == OrderStatus.shipped || status == OrderStatus.delivered,
    )) {
      return OrderStatus.shipped;
    }
    return OrderStatus.processing;
  }

  Order copyWith({
    OrderStatus? status,
    List<OrderEvent>? events,
    Map<String, OrderStatus>? storeStatuses,
  }) => Order(
    id: id,
    number: number,
    createdAt: createdAt,
    items: items,
    subtotal: subtotal,
    discount: discount,
    delivery: delivery,
    total: total,
    address: address,
    paymentMethod: paymentMethod,
    status: status ?? this.status,
    events: events ?? this.events,
    couponCode: couponCode,
    storeStatuses: storeStatuses ?? this.storeStatuses,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'number': number,
    'createdAt': createdAt.toIso8601String(),
    'items': items.map((item) => item.toJson()).toList(),
    'subtotal': subtotal,
    'discount': discount,
    'delivery': delivery,
    'total': total,
    'address': address.toJson(),
    'paymentMethod': paymentMethod.name,
    'status': status.name,
    'events': events.map((event) => event.toJson()).toList(),
    'couponCode': couponCode,
    'storeStatuses': {
      for (final entry in storeStatuses.entries) entry.key: entry.value.name,
    },
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] as String,
    number: json['number'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    items: (json['items'] as List<dynamic>? ?? const [])
        .map((item) => OrderItem.fromJson(item as Map<String, dynamic>))
        .toList(),
    subtotal: (json['subtotal'] as num).toInt(),
    discount: (json['discount'] as num?)?.toInt() ?? 0,
    delivery: (json['delivery'] as num).toInt(),
    total: (json['total'] as num).toInt(),
    address: Address.fromJson(json['address'] as Map<String, dynamic>),
    paymentMethod: PaymentMethodLabel.fromId(
      json['paymentMethod'] as String? ?? 'multicaixaExpress',
    ),
    status: OrderStatus.values.firstWhere(
      (status) => status.name == json['status'],
      orElse: () => OrderStatus.processing,
    ),
    events: (json['events'] as List<dynamic>? ?? const [])
        .map((event) => OrderEvent.fromJson(event as Map<String, dynamic>))
        .toList(),
    couponCode: json['couponCode'] as String?,
    storeStatuses: {
      for (final entry
          in (json['storeStatuses'] as Map<String, dynamic>? ?? const {})
              .entries)
        entry.key: OrderStatus.values.firstWhere(
          (status) => status.name == entry.value,
          orElse: () => OrderStatus.processing,
        ),
    },
  );
}
