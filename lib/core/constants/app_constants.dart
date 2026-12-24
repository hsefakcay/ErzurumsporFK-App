/// Uygulama sabitleri.
/// Lig/sezon bilgisi burada tutulmaz; `IMatchRepository.getLeagueInfo()` ile dinamik alınır.
abstract final class AppConstants {
  static const String appName = 'Erzurumspor FK';

  /// Kulüple resmi bağ olmadığını belirten kısa etiket.
  static const String conceptLabel = 'Taraftar uygulaması (konsept)';
}

/// Asset yolları
abstract final class AppAssets {
  static const String logoPath = 'assets/images/erzurumspor_logo.png';

  /// Bu sezon oynanmış maçlar; `tool/sportsdb/update_results.mjs` ile güncellenir.
  static const String results = 'assets/data/results.json';
  static const String splashBgPath = 'assets/images/splash_bg.jpg';
  static const String _wallpapers = 'assets/images/wallpapers';

  /// Duvar kağıtları, gösterim sırasıyla. İlk dördünü `tool/wallpapers/build.sh` üretir.
  static const List<String> wallpapers = [
    '$_wallpapers/kartal.webp',
    '$_wallpapers/cifte_minare.webp',
    '$_wallpapers/forma.webp',
    '$_wallpapers/palandoken.webp',
    '$_wallpapers/arma.webp',
    '$_wallpapers/stadyum.webp',
  ];
}

/// Dış bağlantılar
abstract final class AppUrls {
  static const String store = 'https://erzurumsporfkstore.org/';

  /// Passo'daki Erzurumspor kombine ve maç biletleri sayfası.
  static const String tickets =
      'https://www.passo.com.tr/tr/kombine/erzurumspor-kombine-mac-biletleri/688746';
}

/// Kulüp sitesinin (erzurumsporfk.org) herkese açık WordPress REST API'si.
/// Haberler, yönetim kurulu ve tesisler buradan okunur; sitede güncellenen içerik
/// uygulamada da görünür.
abstract final class ClubSiteApi {
  static const String postsUrl = 'https://erzurumsporfk.org/wp-json/wp/v2/posts';
  static const String pagesUrl = 'https://erzurumsporfk.org/wp-json/wp/v2/pages';

  /// Kurumsal sayfaların kısa adları (slug).
  static const String boardPageSlug = 'yonetim';
  static const String clubFacilitiesPageSlug = 'kulup-tesisleri';
  static const String campCenterPageSlug = 'tesisler';

  /// Ana sayfada gösterilecek haber sayısı (öne çıkan dahil).
  static const int newsCount = 20;

  /// "Tüm Haberler" sayfasında bir seferde yüklenen haber sayısı.
  static const int newsPageSize = 20;

  /// Uygulamadaki haber kategorilerinin sitedeki WordPress kategori kimlikleri.
  /// Kimlikler `/wp-json/wp/v2/categories` adresinden alındı; sitede kategori
  /// eklenir veya silinirse güncellenmeli.
  static const Map<String, List<int>> newsCategoryIds = {
    'Kulüp': [9, 8, 16], // Kulüp haberleri, Önemli Günler, Bilgi
    'Maç': [5, 10], // Maç Haberleri, Maç Resimleri
    'Transfer': [1],
    'Antrenman': [3],
    'Sağlık Raporu': [14],
    'Basın Açıklamaları': [6],
    'Taraftar': [4],
  };
}

/// TheSportsDB API yapılandırması.
/// Ücretsiz test anahtarı `123` kullanılır; ücretli anahtar repoya yazılmaz.
abstract final class SportsDbApi {
  static const String baseUrl = 'https://www.thesportsdb.com/api/v1/json/123';

  /// Erzurumspor FK takım ID'si.
  static const String teamId = '134272';

  /// Lig bilgisi alınamazsa kullanılan yedek lig ID'si (Süper Lig).
  static const String fallbackLeagueId = '4339';
}

/// Tasarım sabitleri (spacing, radius, vb.)
/// Uygulamanın boşluk ölçeği. Padding, margin ve aralıklarda elle sayı yazmak yerine
/// en yakın basamak kullanılır.
abstract final class AppSpacing {
  static const double xxs = 2.0;
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double smd = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

abstract final class AppRadius {
  static const double sm = 2.0;
  static const double md = 6.0;
  static const double lg = 8.0;
  static const double xl = 12.0;
  static const double xxl = 16.0;
}
