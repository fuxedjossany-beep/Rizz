class Address {
  const Address({
    required this.id,
    required this.label,
    required this.name,
    required this.phone,
    required this.street,
    required this.neighborhood,
    required this.city,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String name;
  final String phone;
  final String street;
  final String neighborhood;
  final String city;
  final bool isDefault;

  String get fullLine => '$street, $neighborhood';

  String get cityLine => '$neighborhood, $city';

  Address copyWith({
    String? label,
    String? name,
    String? phone,
    String? street,
    String? neighborhood,
    String? city,
    bool? isDefault,
  }) => Address(
    id: id,
    label: label ?? this.label,
    name: name ?? this.name,
    phone: phone ?? this.phone,
    street: street ?? this.street,
    neighborhood: neighborhood ?? this.neighborhood,
    city: city ?? this.city,
    isDefault: isDefault ?? this.isDefault,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'label': label,
    'name': name,
    'phone': phone,
    'street': street,
    'neighborhood': neighborhood,
    'city': city,
    'isDefault': isDefault,
  };

  factory Address.fromJson(Map<String, dynamic> json) => Address(
    id: json['id'] as String,
    label: json['label'] as String? ?? 'Casa',
    name: json['name'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    street: json['street'] as String? ?? '',
    neighborhood: json['neighborhood'] as String? ?? '',
    city: json['city'] as String? ?? 'Luanda',
    isDefault: json['isDefault'] as bool? ?? false,
  );
}
