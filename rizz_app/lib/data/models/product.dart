class ProductColor {
  const ProductColor({required this.name, required this.hex});

  final String name;
  final String hex;

  Map<String, dynamic> toJson() => {'name': name, 'hex': hex};

  factory ProductColor.fromJson(Map<String, dynamic> json) =>
      ProductColor(name: json['name'] as String, hex: json['hex'] as String);
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.storeId,
    required this.category,
    required this.description,
    required this.price,
    required this.images,
    required this.rating,
    required this.reviewCount,
    this.compareAtPrice = 0,
    this.colors = const [],
    this.sizes = const [],
    this.badge = '',
    this.featured = false,
    this.isNew = false,
    this.details = const [],
    this.stock = 12,
    this.paused = false,
  });

  final String id;
  final String name;
  final String brand;
  final String storeId;
  final String category;
  final String description;
  final int price;
  final int compareAtPrice;
  final List<String> images;
  final List<ProductColor> colors;
  final List<String> sizes;
  final double rating;
  final int reviewCount;
  final String badge;
  final bool featured;
  final bool isNew;
  final List<String> details;
  final int stock;
  final bool paused;

  String get image => images.isEmpty ? '' : images.first;

  bool get hasSizes => sizes.isNotEmpty;

  bool get hasDiscount => compareAtPrice > price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((compareAtPrice - price) / compareAtPrice) * 100).round();
  }

  bool get soldOut => stock <= 0 && !paused;

  bool get active => stock > 0 && !paused;

  String get statusLabel {
    if (paused) return 'Pausado';
    if (soldOut) return 'Esgotado';
    return 'Ativo';
  }

  Product copyWith({
    String? id,
    String? name,
    String? brand,
    String? storeId,
    String? category,
    String? description,
    int? price,
    int? compareAtPrice,
    List<String>? images,
    List<ProductColor>? colors,
    List<String>? sizes,
    double? rating,
    int? reviewCount,
    String? badge,
    bool? featured,
    bool? isNew,
    List<String>? details,
    int? stock,
    bool? paused,
  }) => Product(
    id: id ?? this.id,
    name: name ?? this.name,
    brand: brand ?? this.brand,
    storeId: storeId ?? this.storeId,
    category: category ?? this.category,
    description: description ?? this.description,
    price: price ?? this.price,
    compareAtPrice: compareAtPrice ?? this.compareAtPrice,
    images: images ?? this.images,
    colors: colors ?? this.colors,
    sizes: sizes ?? this.sizes,
    rating: rating ?? this.rating,
    reviewCount: reviewCount ?? this.reviewCount,
    badge: badge ?? this.badge,
    featured: featured ?? this.featured,
    isNew: isNew ?? this.isNew,
    details: details ?? this.details,
    stock: stock ?? this.stock,
    paused: paused ?? this.paused,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brand': brand,
    'storeId': storeId,
    'category': category,
    'description': description,
    'price': price,
    'compareAtPrice': compareAtPrice,
    'images': images,
    'colors': colors.map((color) => color.toJson()).toList(),
    'sizes': sizes,
    'rating': rating,
    'reviewCount': reviewCount,
    'badge': badge,
    'featured': featured,
    'isNew': isNew,
    'details': details,
    'stock': stock,
    'paused': paused,
  };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
    id: json['id'] as String,
    name: json['name'] as String,
    brand: json['brand'] as String? ?? '',
    storeId: json['storeId'] as String? ?? '',
    category: json['category'] as String? ?? 'todos',
    description: json['description'] as String? ?? '',
    price: (json['price'] as num?)?.toInt() ?? 0,
    compareAtPrice: (json['compareAtPrice'] as num?)?.toInt() ?? 0,
    images: (json['images'] as List<dynamic>? ?? const [])
        .map((image) => image as String)
        .toList(),
    colors: (json['colors'] as List<dynamic>? ?? const [])
        .map((color) => ProductColor.fromJson(color as Map<String, dynamic>))
        .toList(),
    sizes: (json['sizes'] as List<dynamic>? ?? const [])
        .map((size) => size as String)
        .toList(),
    rating: (json['rating'] as num?)?.toDouble() ?? 0,
    reviewCount: (json['reviewCount'] as num?)?.toInt() ?? 0,
    badge: json['badge'] as String? ?? '',
    featured: json['featured'] as bool? ?? false,
    isNew: json['isNew'] as bool? ?? false,
    details: (json['details'] as List<dynamic>? ?? const [])
        .map((detail) => detail as String)
        .toList(),
    stock: (json['stock'] as num?)?.toInt() ?? 0,
    paused: json['paused'] as bool? ?? false,
  );
}
