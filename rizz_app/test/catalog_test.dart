import 'package:flutter_test/flutter_test.dart';
import 'package:rizz/data/catalog_repository.dart';

void main() {
  final catalog = CatalogRepository.seeded();

  test('seeded catalog exposes products and stores', () {
    expect(catalog.products, isNotEmpty);
    expect(catalog.stores, hasLength(4));
    expect(catalog.productById('sneaker-urban-01')?.name, 'Sapatilha Urban 01');
    expect(catalog.storeById('kula').name, 'Kota Studio');
  });

  test('search is accent and case insensitive', () {
    final results = catalog.search('sapatilha');
    expect(results, isNotEmpty);
    expect(results.every((product) => product.category == 'tenis'), isTrue);

    final accented = catalog.search('oculos');
    expect(accented.any((product) => product.name == 'Óculos Noire'), isTrue);
  });

  test('filters by category, store and maximum price', () {
    final tech = catalog.search('', category: 'tecnologia');
    expect(tech, isNotEmpty);
    expect(tech.every((product) => product.category == 'tecnologia'), isTrue);

    final kula = catalog.search('', storeId: 'kula');
    expect(kula, isNotEmpty);
    expect(kula.every((product) => product.storeId == 'kula'), isTrue);

    final cheap = catalog.search('', maxPrice: 20000);
    expect(cheap, isNotEmpty);
    expect(cheap.every((product) => product.price <= 20000), isTrue);
  });

  test('sorts by price ascending and descending', () {
    final ascending = catalog.search('', sort: 'price-asc');
    final descending = catalog.search('', sort: 'price-desc');
    expect(ascending.first.price, lessThanOrEqualTo(ascending.last.price));
    expect(descending.first.price, greaterThanOrEqualTo(descending.last.price));
  });

  test('related products prefer the same store or category', () {
    final product = catalog.productById('sneaker-urban-01')!;
    final related = catalog.relatedTo(product);
    expect(related, isNotEmpty);
    expect(related.any((item) => item.id == product.id), isFalse);
  });
}
