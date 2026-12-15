enum WalletTransactionType { cashback, purchase, refund, topup, bonus }

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    required this.type,
  });

  final String id;
  final String title;
  final String subtitle;
  final int amount;
  final DateTime date;
  final WalletTransactionType type;

  bool get isCredit => amount >= 0;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'amount': amount,
    'date': date.toIso8601String(),
    'type': type.name,
  };

  factory WalletTransaction.fromJson(Map<String, dynamic> json) =>
      WalletTransaction(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        subtitle: json['subtitle'] as String? ?? '',
        amount: (json['amount'] as num?)?.toInt() ?? 0,
        date: DateTime.parse(json['date'] as String),
        type: WalletTransactionType.values.firstWhere(
          (type) => type.name == json['type'],
          orElse: () => WalletTransactionType.purchase,
        ),
      );
}

enum AppNotificationType { order, promo, store, system }

/// Who should see a notification. The notification centre shows the list for
/// the surface the account is using right now, so a seller update never looks
/// like a buyer update.
enum NotificationAudience { buyer, seller, both }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    required this.type,
    this.read = false,
    this.audience = NotificationAudience.buyer,
    this.route,
    this.storeId,
  });

  final String id;
  final String title;
  final String body;
  final DateTime date;
  final AppNotificationType type;
  final bool read;
  final NotificationAudience audience;

  /// Deep link opened when the notification is tapped.
  final String? route;

  /// Store that should see a seller notification. Buyer notifications leave it
  /// null; the seller centre filters by the active store.
  final String? storeId;

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    title: title,
    body: body,
    date: date,
    type: type,
    read: read ?? this.read,
    audience: audience,
    route: route,
    storeId: storeId,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'date': date.toIso8601String(),
    'type': type.name,
    'read': read,
    'audience': audience.name,
    'route': route,
    'storeId': storeId,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        date: DateTime.parse(json['date'] as String),
        type: AppNotificationType.values.firstWhere(
          (type) => type.name == json['type'],
          orElse: () => AppNotificationType.system,
        ),
        read: json['read'] as bool? ?? false,
        audience: NotificationAudience.values.firstWhere(
          (audience) => audience.name == json['audience'],
          orElse: () => NotificationAudience.buyer,
        ),
        route: json['route'] as String?,
        storeId: json['storeId'] as String?,
      );
}
