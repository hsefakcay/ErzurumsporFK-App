import '../../core/constants/app_constants.dart';
import '../../domain/models/product.dart';
import '../../domain/repositories/repositories.dart';

/// Mağaza vitrini: kulüp mağazasındaki 2026-27 maç formaları.
/// Ürünler elle seçilir; mağazada ürün değişirse bu liste güncellenir.
/// Görseller mağazanın 500x500 küçük resimleridir.
class StaticShopRepository implements IShopRepository {
  static const _image = '${AppUrls.store}Resim/Minik/500x500_thumb_';
  static const _jerseys = '${AppUrls.store}mac-formalari/';

  static const _products = [
    Product(
      id: 'efsane-cubuklu-kisa-kol',
      name: '2026-27 Efsane Çubuklu Kısa Kol',
      category: 'Formalar',
      imageUrl: '${_image}efsaneksa.png?v=10',
      productUrl: '${_jerseys}prd-2026-2027-efsane-cubuklu-mac-formasi-kisa-kol-orjinal-renk',
    ),
    Product(
      id: 'efsane-cubuklu-uzun-kol',
      name: '2026-27 Efsane Çubuklu Uzun Kol',
      category: 'Formalar',
      imageUrl: '${_image}efsaneuzn.png?v=7',
      productUrl:
          '${_jerseys}prd-2026-2027-efsane-cubuklu-mac-formasi-uzun-kol-orjinal-renk-orjinal-renk',
    ),
    Product(
      id: 'gokboru',
      name: '2026-27 Gökbörü Maç Forması',
      category: 'Formalar',
      imageUrl: '${_image}dadasgokboru_2.png?v=6',
      productUrl: '${_jerseys}prd-2026-2027-gokboru-mac-formasi-m',
    ),
    Product(
      id: 'palandoken',
      name: '2026-27 Palandöken Maç Forması',
      category: 'Formalar',
      imageUrl: '${_image}palandoken_22.png?v=4',
      productUrl: '${_jerseys}prd-2026-2027-palandoken-mac-formasi-palandoken',
    ),
    Product(
      id: 'pence',
      name: '2026-27 Pençe Maç Forması',
      category: 'Formalar',
      imageUrl: '${_image}pnce.png?v=5',
      productUrl: '${_jerseys}prd-2026-2027-pence-mac-formasi-orjinal-renk',
    ),
  ];

  @override
  List<Product> getProducts() => _products;

  @override
  Product? getFeaturedProduct() => _products.firstOrNull;

  @override
  String getStoreUrl() => AppUrls.store;
}
