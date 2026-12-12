import 'package:erzurumsporfk/core/constants/app_constants.dart';
import 'package:erzurumsporfk/data/repositories/static_shop_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final repository = StaticShopRepository();
  final products = repository.getProducts();

  test('2026-27 formalarını listeler', () {
    expect(products, hasLength(5));
    expect(products.every((p) => p.name.startsWith('2026-27 ')), isTrue);
  });

  test('id\'ler benzersiz', () {
    expect(products.map((p) => p.id).toSet(), hasLength(products.length));
  });

  test('görseller ve ürün linkleri kulüp mağazasında', () {
    for (final product in products) {
      expect(product.imageUrl, startsWith('${AppUrls.store}Resim/'), reason: product.id);
      expect(
        product.productUrl,
        startsWith('${AppUrls.store}mac-formalari/prd-'),
        reason: product.id,
      );
    }
    expect(products.map((p) => p.productUrl).toSet(), hasLength(products.length));
  });

  test('öne çıkan ürün listenin ilki, mağaza adresi AppUrls.store', () {
    expect(repository.getFeaturedProduct(), products.first);
    expect(repository.getStoreUrl(), AppUrls.store);
  });
}
