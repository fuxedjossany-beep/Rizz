class Store {
  const Store({
    required this.id,
    required this.name,
    required this.handle,
    required this.bio,
    required this.coverAsset,
    required this.colorHex,
    required this.rating,
    required this.reviewCount,
    required this.followers,
    required this.location,
    required this.deliveryFee,
    this.verified = true,
  });

  final String id;
  final String name;
  final String handle;
  final String bio;

  /// Bundle asset or `data:image/...;base64` photo picked by the seller.
  final String coverAsset;
  final String colorHex;
  final double rating;
  final int reviewCount;
  final int followers;
  final String location;
  final int deliveryFee;
  final bool verified;

  String get initials {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || words.first.isEmpty) return 'R';
    if (words.length == 1) return words.first.substring(0, 1).toUpperCase();
    return (words.first.substring(0, 1) + words.last.substring(0, 1))
        .toUpperCase();
  }

  Store copyWith({
    String? id,
    String? name,
    String? handle,
    String? bio,
    String? coverAsset,
    String? colorHex,
    double? rating,
    int? reviewCount,
    int? followers,
    String? location,
    int? deliveryFee,
    bool? verified,
  }) => Store(
    id: id ?? this.id,
    name: name ?? this.name,
    handle: handle ?? this.handle,
    bio: bio ?? this.bio,
    coverAsset: coverAsset ?? this.coverAsset,
    colorHex: colorHex ?? this.colorHex,
    rating: rating ?? this.rating,
    reviewCount: reviewCount ?? this.reviewCount,
    followers: followers ?? this.followers,
    location: location ?? this.location,
    deliveryFee: deliveryFee ?? this.deliveryFee,
    verified: verified ?? this.verified,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'handle': handle,
    'bio': bio,
    'coverAsset': coverAsset,
    'colorHex': colorHex,
    'rating': rating,
    'reviewCount': reviewCount,
    'followers': followers,
    'location': location,
    'deliveryFee': deliveryFee,
    'verified': verified,
  };

  factory Store.fromJson(Map<String, dynamic> json) => Store(
    id: json['id'] as String,
    name: json['name'] as String? ?? 'Loja',
    handle: json['handle'] as String? ?? '',
    bio: json['bio'] as String? ?? '',
    coverAsset: json['coverAsset'] as String? ?? '',
    colorHex: json['colorHex'] as String? ?? '#14503B',
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
    followers: (json['followers'] as num?)?.toInt() ?? 0,
    location: json['location'] as String? ?? '',
    deliveryFee: (json['deliveryFee'] as num?)?.toInt() ?? 0,
    verified: json['verified'] as bool? ?? false,
  );
}
