# CLAUDE.md

Bu dosya, Claude Code'un bu projede çalışırken bilmesi gerekenleri anlatır. Yol haritası ve yapılacaklar listesi: **[ROADMAP.md](ROADMAP.md)**.

## Proje

Erzurumspor FK için Flutter ile geliştirilen **taraftar/konsept mobil uygulaması**. Amaç, kulüp yönetimine gösterilecek bir demo hazırlamak ve kulüp onay verirse resmi uygulamaya dönüştürmek.
- Kulüple henüz resmi bir bağ YOK. Kodda, README'de veya mağaza metinlerinde uygulamayı "resmi" olarak tanıtma.
- İlham kaynağı ve içerik referansı: https://erzurumsporfk.org/ (haber kategorileri, kadro, kurumsal sayfalar, bilet linkleri).
- Geliştirici: Hüseyin Sefa Akçay (tek kişi). Kullanıcıyla Türkçe konuş.
- Hedef platformlar yalnızca **iOS ve Android**. Web, Windows, macOS ve Linux klasörleri kaldırıldı; yeniden ekleme.

## Komutlar

```bash
flutter pub get            # bağımlılıklar
flutter analyze            # her değişiklikten sonra temiz olmalı
flutter test               # testler
flutter run                # cihaz/simülatörde çalıştır
node tool/sportsdb/update_results.mjs        # oynanmış maç dosyasını günceller (istekler arası bekler)
node tool/firestore/sync_squad.mjs           # kadro eşitleme: değişiklikleri gösterir, yazmaz
node tool/firestore/sync_squad.mjs --apply   # gerçek Firestore'a yazar (servis hesabı gerekir, dikkat)
```

## Mimari

Clean Architecture + Repository Pattern. Bağımlılıklar `main.dart` içinde elle oluşturulup sayfalara constructor ile veriliyor (DI paketi yok).

```
lib/
├── core/           # constants (AppConstants, AppAssets, AppUrls, AppSpacing, AppRadius), theme (AppColors, AppTextStyles, AppTheme)
├── data/
│   ├── offline/        # OfflineHttpClient (JSON yanıtlarını diske yazar, internet yokken verir), DiskStore, ResultsArchive
│   └── repositories/   # FirebaseSquadRepository, WordPressNews/ClubRepository, StaticShopRepository, Match & StandingsRepository (TheSportsDB), Mock*
├── domain/
│   ├── models/         # Match, LeagueInfo, NewsArticle, NewsPage, Player, StaffMember, Product, Standing, BoardMember, Facility
│   └── repositories/   # repositories.dart → tüm I*Repository arayüzleri
└── presentation/
    ├── pages/          # home, all_news, news_detail, fixture, squad, shop, board, facilities, wallpapers, about, splash, main_shell.dart
    └── widgets/        # ortak widget'lar, durum görünümleri, drawer, app bar, bottom nav
tool/
├── sportsdb/       # update_results.mjs (oynanmış maçları assets/data/results.json'a yazar)
└── firestore/      # squad.json + sync_squad.mjs (kadroyu Firestore'a senkronlar, Node)
```

Kurallar:
- Sayfalar yalnızca `domain/repositories` arayüzlerine bağımlı olsun; somut repository'yi sayfa içinde oluşturma.
- Yeni veri kaynağı = önce arayüz (`repositories.dart`), sonra `data/repositories/` altında implementasyon, sonra `main.dart`'ta bağla.
- Model ↔ JSON dönüşümleri model içinde `fromJson` / `fromSportsDbJson` factory'leriyle.
- Her sayfa kendi klasöründe; sayfaya özel widget'lar `pages/<sayfa>/widgets/` altında, sayfa başına tek sorumluluk.
- Renk, yazı tipi, boşluk değerlerini hardcode etme: `AppColors`, `AppTextStyles`, `AppSpacing`, `AppRadius` kullan.
- State yönetimi şu an `StatefulWidget` + `FutureBuilder`. Yeni bir state management paketi eklemeden önce kullanıcıya sor.
- Kod içi yorumlar ve UI metinleri Türkçe.

## Veri kaynakları

- **TheSportsDB** (`https://www.thesportsdb.com/api/v1/json/123`), ücretsiz test anahtarı `123`. URL ve ID'ler `SportsDbApi` (core/constants) içinde; repository'lerde tekrar yazma.
  - Takım ID: `134272` (Erzurumspor FK). Süper Lig ID: `4339`. Lig/sezon bilgisi `MatchRepository.getLeagueInfo()` ile dinamik alınıyor, sabit yazma.
  - Ücretsiz anahtar kısa sürede ~10 istekten sonra ~2 dakika engelliyor (HTTP 429). Yeni istek eklerken açılıştaki toplamı artırma; seyrek değişen veri için `OfflineHttpClient.reuseFor` kullan.
  - Oynanmış maçlar `ResultsArchive`'da: başlangıç kaydı `assets/data/results.json`, yenileri telefonda birikir.
  - Ücretli plana geçiş yalnızca kulüp onayından sonra. Ücretli API anahtarı ekleme, repoya da yazma.
- **Kulüp sitesi (WordPress REST API)**: haberler `https://erzurumsporfk.org/wp-json/wp/v2/posts` adresinden canlı okunur (`ClubSiteApi`, `WordPressNewsRepository`). En yeni yazı öne çıkan haber olur. Haber için Firestore'a veri girilmez; siteye girilen haber uygulamada görünür.
  - Yönetim kurulu (`yonetim` sayfası) ve tesisler (`kulup-tesisleri`, `tesisler` sayfaları) da aynı API'nin `pages` uç noktasından okunur (`WordPressClubRepository`). Yönetim sayfası "Team Members" eklentisinin HTML'iyle (`tmm_member`) parse ediliyor; site teması değişirse `BoardMember.listFromWordPressHtml` güncellenmeli.
- **Firebase** (proje: `erzurumspor-app`): Firestore'da oyuncu ve personel koleksiyonları (`teams/erzurumspor/players`, `staffs`). Görseller Storage'da değil, kulüp sitesinden doğrudan çekilir. Eski `news` koleksiyonu artık okunmuyor.
- **Mağaza**: `StaticShopRepository` erzurumsporfkstore.org'daki güncel formaları (görsel + ad + ürün linki) listeler; fiyat gösterilmez, "Hemen Al" ürün sayfasını açar. Mağazada ürün değişince bu liste elle güncellenir.
- **Mock**: `MockMatchRepository`, `MockNewsRepository`, `MockSquadRepository` test/yedek amaçlı; uygulamada kullanılmıyor.
- **Dış linkler**: Store `https://erzurumsporfkstore.org/`. Biletler: kombine → passo.com.tr, maç bileti/SSS → passolig.com.tr.

## Güvenlik ve sınırlar

- `firestore.rules` / `storage.rules`: herkes okur, yazma yalnızca `admin` custom claim'i olan kullanıcı. Yeni koleksiyon eklenirse kurallara da ekle.
- Service account JSON, `.env`, özel anahtarlar asla commit'lenmesin (`.gitignore`'da tanımlı). `lib/firebase_options.dart` içindeki Firebase istemci anahtarları normal, ama güvenliği Firestore/Storage kuralları sağlamalı.
- Import script'leri gerçek Firestore'a yazar. Kullanıcı açıkça istemeden çalıştırma.
- Görseller kulüp sitesinden (erzurumsporfk.org) ve mağazadan (erzurumsporfkstore.org) doğrudan çekilir; Firebase Storage'a kopyalama. Görsel gösteren her widget'ta yükleniyor/hata yedeği (placeholder, `errorWidget`) olsun, çünkü sitedeki adresler değişebilir.
- Yeni paket eklemeden, Firebase planını veya proje ayarlarını değiştirmeden önce kullanıcıya sor.

## Çalışma şekli

1. İşe başlamadan önce [ROADMAP.md](ROADMAP.md) dosyasındaki ilgili fazı oku. Fazların sırasına uy.
2. Küçük, odaklı değişiklikler yap. Her görevden sonra `flutter analyze` çalıştır, varsa testleri çalıştır.
3. Bir roadmap maddesi bitince ROADMAP.md'de `[ ]` → `[x]` yap.
4. Yeni mantık (model parse, repository, tarih/format yardımcıları) için unit test yaz. Kritik ekranlar için widget testi ekle. Hedef: `test/` altında gerçek testler (şu an placeholder var).
5. Commit mesajları kısa ve İngilizce, Conventional Commits (`feat: add news detail page`, `fix: ...`, `chore: ...`). Commit/push yalnızca kullanıcı isteyince.
   - Her iş `main`'den açılan kendi branch'inde: `feature/…`, `fix/…`, `chore/…`, `docs/…`, `refactor/…`, `test/…`. `main`'e doğrudan commit atma; PR ile birleştir.
   - Biçimlendirme: `dart format lib test` (satır genişliği 100, `analysis_options.yaml`'da sabit). Üretilmiş `lib/firebase_options.dart` dosyasını formatlama.
   - Her PR'da GitHub Actions (`.github/workflows/ci.yml`) biçim, analyze ve testleri çalıştırır. Flutter yükseltilince oradaki `flutter-version` da güncellenmeli.
6. Demo kalitesi öncelikli: görünür her buton çalışmalı, her liste yükleniyor/hata/boş durumunu göstermeli.

## Kadro verisini güncelleme

- Tek kaynak `tool/firestore/squad.json`: kulüp sitesindeki A Takımı, Teknik Kadro ve Destek Ekibi sayfaları. Görseller sitedeki kart görselleri (isim ve numara üzerinde basılı).
- Mevkiler sitedeki gibi: yalnızca kaleciler `Kaleci`, diğer oyuncularda boş. `order` alanı sitedeki sıradır.
- `tool/firestore/sync_squad.mjs` Firestore'u JSON ile birebir eşitler: belge kimlikleri isimden türetilir (`erkan-anapa`), listede olmayan kayıtlar silinir. Harici paket kullanmaz.
- Önce argümansız çalıştırıp değişiklik listesini kontrol et; yazmak için servis hesabıyla `--apply`.
