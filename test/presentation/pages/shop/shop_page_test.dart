import 'package:erzurumsporfk/domain/models/product.dart';
import 'package:erzurumsporfk/domain/repositories/repositories.dart';
import 'package:erzurumsporfk/presentation/pages/shop/shop_page.dart';
import 'package:erzurumsporfk/presentation/pages/shop/widgets/product_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _FakeShopRepository implements IShopRepository {
  @override
  List<Product> getProducts() => const [
    Product(
      id: 'a',
      name: 'Gökbörü Forması',
      category: 'Formalar',
      imageUrl: 'https://example.com/a.png',
      productUrl: 'https://example.com/a',
    ),
    Product(
      id: 'b',
      name: 'Pençe Forması',
      category: 'Formalar',
      imageUrl: 'https://example.com/b.png',
      productUrl: 'https://example.com/b',
    ),
  ];

  @override
  Product? getFeaturedProduct() => getProducts().first;

  @override
  String getStoreUrl() => 'https://example.com/';
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('ürün adlarını ve "Hemen Al" butonlarını gösterir, fiyat yok', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ShopPage(shopRepository: _FakeShopRepository())),
      ),
    );

    expect(find.text('Gökbörü Forması'), findsOneWidget);
    expect(find.text('Pençe Forması'), findsOneWidget);
    // Banner'da bir, her ürün kartında bir tane.
    expect(find.text('Hemen Al'), findsNWidgets(3));
    expect(find.textContaining('TL'), findsNothing);

    // Görsel alanı 3:4: mağaza görsellerinin yanındaki beyaz şeritler görünmez.
    for (final element in find.byType(ProductImage).evaluate()) {
      expect(element.size!.aspectRatio, closeTo(ProductImage.posterAspectRatio, 0.01));
    }

    // Banner'ın otomatik kaydırma zamanlayıcısını kapat.
    await tester.pumpWidget(const SizedBox());
  });
}
