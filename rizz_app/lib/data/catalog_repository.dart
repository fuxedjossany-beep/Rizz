import 'models/product.dart';
import 'models/store.dart';
import 'seed_data.dart';

class CatalogRepository {
  CatalogRepository({
    required List<Product> products,
    required List<Store> stores,
  }) : products = List.unmodifiable(products),
       stores = List.unmodifiable(stores);

  factory CatalogRepository.seeded() =>
      CatalogRepository(products: seedProducts, stores: seedStores);

  final List<Product> products;
  final List<Store> stores;

  late final Map<String, Product> _productsById = {
    for (final product in products) product.id: product,
  };

  late final Map<String, Store> _storesById = {
    for (final store in stores) store.id: store,
  };

  Product? productById(String id) => _productsById[id];

  Store storeById(String id) => _storesById[id] ?? _placeholder(id);

  /// Never borrow another merchant's identity for an unknown id — a missing
  /// store shows up as its own neutral storefront instead.
  Store _placeholder(String id) => Store(
    id: id,
    name: 'Loja',
    handle: '',
    bio: '',
    coverAsset: '',
    colorHex: '#14503B',
    rating: 0,
    reviewCount: 0,
    followers: 0,
    location: '',
    deliveryFee: 0,
    verified: false,
  );

  Store? storeOrNull(String id) => _storesById[id];

  List<Product> get featured =>
      products.where((product) => product.featured).toList();

  List<Product> get newArrivals =>
      products.where((product) => product.isNew).toList();

  List<Product> byCategory(String category) {
    if (category == 'todos' || category.isEmpty) return products;
    return products.where((product) => product.category == category).toList();
  }

  List<Product> byStore(String storeId) =>
      products.where((product) => product.storeId == storeId).toList();

  /// Every storefront on the marketplace, including the ones opened on this
  /// device. New sellers should appear here as soon as they create a store.
  List<Store> get featuredStores =>
      stores.where((store) => store.id.isNotEmpty).toList();

  List<Product> relatedTo(Product product, {int limit = 6}) {
    final sameCategory = products
        .where(
          (item) =>
              item.id != product.id &&
              (item.category == product.category ||
                  item.storeId == product.storeId),
        )
        .toList();
    sameCategory.sort((a, b) {
      final aScore =
          (a.storeId == product.storeId ? 2 : 0) +
          (a.category == product.category ? 1 : 0);
      final bScore =
          (b.storeId == product.storeId ? 2 : 0) +
          (b.category == product.category ? 1 : 0);
      return bScore.compareTo(aScore);
    });
    return sameCategory.take(limit).toList();
  }

  List<Product> search(
    String query, {
    String category = 'todos',
    String storeId = 'todos',
    int? maxPrice,
    String sort = 'relevance',
  }) {
    final normalized = _normalize(query);
    var results = products.where((product) {
      if (category != 'todos' && product.category != category) return false;
      if (storeId != 'todos' && product.storeId != storeId) return false;
      if (maxPrice != null && product.price > maxPrice) return false;
      if (normalized.isEmpty) return true;
      final haystack = _normalize(
        '${product.name} ${product.brand} ${product.category} '
        '${storeById(product.storeId).name}',
      );
      return haystack.contains(normalized);
    }).toList();

    switch (sort) {
      case 'price-asc':
        results.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price-desc':
        results.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        results.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'newest':
        results.sort((a, b) {
          final aNew = a.isNew ? 1 : 0;
          final bNew = b.isNew ? 1 : 0;
          return bNew.compareTo(aNew);
        });
        break;
      default:
        results.sort((a, b) {
          final aFeatured = a.featured ? 1 : 0;
          final bFeatured = b.featured ? 1 : 0;
          return bFeatured.compareTo(aFeatured);
        });
    }
    return results;
  }

  String _normalize(String input) {
    const accents = {
      'á': 'a',
      'à': 'a',
      'â': 'a',
      'ã': 'a',
      'ä': 'a',
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'í': 'i',
      'ì': 'i',
      'î': 'i',
      'ï': 'i',
      'ó': 'o',
      'ò': 'o',
      'ô': 'o',
      'õ': 'o',
      'ö': 'o',
      'ú': 'u',
      'ù': 'u',
      'û': 'u',
      'ü': 'u',
      'ç': 'c',
    };
    var value = input.toLowerCase().trim();
    for (final entry in accents.entries) {
      value = value.replaceAll(entry.key, entry.value);
    }
    return value;
  }
}
