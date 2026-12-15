import 'address.dart';

class UserProfile {
  const UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    required this.balance,
    required this.tier,
    required this.points,
    required this.addresses,
  });

  final String name;
  final String phone;
  final String email;
  final int balance;
  final String tier;
  final int points;
  final List<Address> addresses;

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  Address? get defaultAddress {
    if (addresses.isEmpty) return null;
    return addresses.firstWhere(
      (address) => address.isDefault,
      orElse: () => addresses.first,
    );
  }

  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    int? balance,
    String? tier,
    int? points,
    List<Address>? addresses,
  }) => UserProfile(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    email: email ?? this.email,
    balance: balance ?? this.balance,
    tier: tier ?? this.tier,
    points: points ?? this.points,
    addresses: addresses ?? this.addresses,
  );
}
