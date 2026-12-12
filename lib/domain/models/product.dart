/// Mağaza vitrinindeki ürün. Uygulama fiyat göstermez ve satış yapmaz;
/// "Hemen Al" ürünün kulüp mağazasındaki sayfasını açar.
class Product {
  final String id;
  final String name;
  final String category;
  final String imageUrl;

  /// Ürünün erzurumsporfkstore.org'daki sayfası.
  final String productUrl;

  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.productUrl,
  });
}
