# Erzurumspor FK Mobil Uygulaması — Yol Haritası

> Hedef: Kulüp yöneticilerine **yüz yüze gösterilebilecek**, gerçek veriyle çalışan, "bunu yarın yayına alabiliriz" dedirtecek bir demo hazırlamak.
> Hazırlayan: Hüseyin Sefa Akçay · Son güncelleme: 15 Aralık 2026

## Zaman çerçevesi

| Dönem | Odak | Haftalık süre |
|---|---|---|
| 10 Ara – 31 Oca 2027 | Faz 0 → Faz 3 (demo + sunum paketi) | 4–6 saat |
| 1 – 28 Şub 2027 | **Proje dondurulur** (YÖKDİL/1 sınavı 28 Şubat) — sadece kulüpten randevu talebi | 0–1 saat |
| Mart 2027 başı | Fiziksel görüşme | — |
| Görüşme sonrası | Faz 4 (resmileşme) — yalnızca kulüp "evet" derse | — |

Kural: Bir faz bitmeden sonrakine geçme. Her fazın sonunda `git commit` + `git push`.

---

## Mevcut durum (9 Aralık 2026 itibarıyla)

**Hazır olanlar**
- Clean Architecture (core / data / domain / presentation), repository arayüzleri, koyu tema + kulüp renkleri
- Ana sayfa (öne çıkan haber, sıradaki maç, haber listesi) — haberler Firestore'dan
- Fikstür + puan durumu — TheSportsDB'den gerçek veri, lig/sezon dinamik (`LeagueInfo`)
- Kadro (futbolcular, teknik kadro, destek ekibi) — Firestore'dan
- Mağaza vitrini (mock ürünler) + store linki, duvar kağıtları, Hakkımızda, sosyal medya/iletişim

**Eksikler / sorunlar**
- [x] Local değişiklikler GitHub'a gönderilmemiş (GitHub'daki sürüm hâlâ mock maç verisi kullanıyor)
- [x] Haber detay sayfası yok — haber kartları tıklanmıyor, "Detayları Gör" ve "Tümünü Gör" butonları boş (detay sayfası ve "Tüm Haberler" eklendi)
- [x] Drawer'da "Yönetim Kurulu", "Tesisler" sayfaları eklendi (kulüp sitesinden canlı). "Başarılar" kulüp sitesinde kaynak olmadığı için menüden kaldırıldı
- [x] `AppConstants` eski: `Trendyol 1. Lig`, `2023/2024`
- [x] `pubspec.yaml` açıklaması ve README "resmi uygulama" diyor — kulüp onayı olmadan **konsept/taraftar uygulaması** olarak etiketlenmeli
- [x] Bilet bölümü yok (kulüp sitesinde Passo / Passolig yönlendirmeleri var) — sıradaki maç kartında Passo butonu var
- [ ] Bildirim (push) yok
- [ ] Kulüp personelinin içerik girebileceği yönetim paneli yok. Haberler, yönetim kurulu ve tesisler zaten kulüp sitesinden canlı geliyor; kadro `tool/firestore/sync_squad.mjs` ile giriliyor
- [x] Kadro verisi 2025 sonbaharından; Süper Lig kadrosu ve görseller güncellenmeli (2026-27 kadrosu Firestore'da, 12 Aralık 2026)
- [x] Firestore güvenlik kuralları (`firestore.rules`) repoda yok
- [ ] Testler yok (`test/widget_test.dart` placeholder) — model/repository unit testleri eklendi; widget testleri Faz 1'de
- [ ] Hata/boş durum yönetimi tutarsız (repository'ler hataları yutuyor, standings `rethrow` ediyor); pull-to-refresh yok
- [x] `ShopPageMixin` yarım (TODO) — ya tamamlanmalı ya silinmeli
- [x] `firebase_database` paketi kullanılıyor mu kontrol edilmeli; kullanılmıyorsa kaldırılmalı

---

## Faz 0 — Hijyen (1 hafta)

- [x] Local değişiklikleri anlamlı commit'lere böl, GitHub'a push et
- [x] `AppConstants`'taki lig/sezon sabitlerini kaldır veya `LeagueInfo`'dan türet
- [x] "Resmi" ifadelerini değiştir: pubspec açıklaması, README, Hakkımızda → "Erzurumspor FK taraftar uygulaması (konsept)". README'ye "kulüple resmi bağı yoktur" notu
- [x] `flutter analyze` temiz olsun; kullanılmayan paket/dosyaları temizle (`ShopPageMixin`, gerekirse `firebase_database`)
- [x] `firestore.rules` ekle: herkes okuyabilir, yazma yalnızca admin rolü
- [x] `.gitignore` kontrolü: service account / `.env` / anahtar dosyaları repoya girmesin

## Faz 1 — Demo için çekirdek deneyim (2 hafta)

Görüşmede yöneticinin elinde telefonla gezineceği akışlar kusursuz olmalı.

- [x] **Haber detay sayfası:** görsel, başlık, kategori, tarih, içerik; paylaş butonu
- [x] **Tüm haberler sayfası:** kategori filtresi (sitedeki kategoriler: Kulüp, Maç, Transfer, Antrenman, Sağlık Raporu, Basın Açıklamaları, Taraftar), sayfa sayfa yükleme, aşağı çekerek yenileme
- [ ] **Maç detay sayfası:** skor, tarih/saat, stat, (API veriyorsa) goller/kartlar
- [ ] **Bilet:** kombine → passo.com.tr, maç bileti / SSS → passolig.com.tr (kulüp sitesindeki linklerle aynı). Passo butonu var; Passolig (maç bileti/SSS) linki henüz yok
- [x] **Güncel Süper Lig kadrosu:** import script'lerini güncelle. Görseller kulüp sitesinden doğrudan çekilir; Firebase Storage'a taşınmaz (karar: 12 Aralık 2026 — kulüp içeriği tek kaynaktan, ek maliyet ve senkron yükü olmadan)
- [x] Drawer'daki boş sayfalar: Yönetim Kurulu, Tesisler (Yüksek İrtifa Kamp Merkezi dahil) — kulüp sitesinden canlı. Başarılar için sitede kaynak yok, menüden kaldırıldı
- [ ] Yükleniyor / hata / boş durumları için ortak widget'lar; tüm listelerde pull-to-refresh
- [ ] Açılış performansı: splash süresi, görsel önbellek

## Faz 2 — Kulübe değer katan özellikler (2 hafta)

Kulübün "web sitemiz zaten var" itirazına cevap verecek kısım.

- [ ] **Push bildirimleri (FCM):** konu (topic) bazlı — `mac` (maç başladı/bitti/gol), `haber`, `transfer`, `bilet`. Kullanıcı ayarlardan seçebilsin. Demo için bildirimler Firebase Console'dan manuel gönderilebilir (ek maliyet yok)
- [ ] **Yönetim paneli (MVP):** Flutter Web, aynı repo (ayrı giriş noktası, ör. `lib/admin/main_admin.dart`). Firebase Auth ile giriş, kadro güncelle (bugün `sync_squad.mjs` ile yapılan iş). Haberler kulüp sitesinin WordPress panelinden yönetildiği için panelde haber ekleme gerekmez (karar: 15 Aralık 2026). Panel = kulübün kendi içeriğini yönetebilmesi → bağımlılık yok. Web platformu repodan kaldırıldı; panele başlarken `flutter create --platforms=web .` ve `flutterfire configure` ile geri eklenmeli
- [ ] **Maç günü kartı:** ana sayfada maç gününe geri sayım, bilet butonu, stat bilgisi
- [x] (Opsiyonel) Mağaza: mock ürünler yerine erzurumsporfkstore.org'a derin linkli öne çıkan ürünler (2026-27 formaları)

## Faz 3 — Sunum paketi (1 hafta, en geç 31 Ocak)

- [ ] **Test sürümleri:** iOS TestFlight (kişisel geliştirici hesabı, iç test) + Android APK / Firebase App Distribution
- [ ] **Tanıtım videosu (60 sn):** açılış → haber → fikstür/puan durumu → kadro → bilet → bildirim örneği → yönetim paneli
- [ ] **Tek sayfa teklif (PDF):**
  - Sorun: kulübün mobil uygulaması yok; Süper Lig kulüplerinin çoğunda var
  - Çözüm + ekran görüntüleri
  - Kulübün sağlaması gerekenler: içerik, Apple/Google geliştirici hesapları (kulüp adına), marka kullanım izni
  - Maliyetler: geliştirici hesapları, veri API'si (ücretli plan), Firebase kullanımı
  - Model: 1 sezon ücretsiz pilot → sonrasında bakım/geliştirme anlaşması; uygulamada "Geliştiren" kredisi ve referans mektubu
  - İletişim bilgileri
- [ ] **Demo cihazı:** uygulama yüklü, internet olmadan da çökmeyen (önbellekli) bir telefon
- [ ] **Görüşme provası:** 5 dakikalık anlatım + olası sorular (Kim bakım yapacak? Veriler nereden? Maliyet? KVKK? Mevcut ajansla çakışma?)

## Görüşmeye giden yol (Şubat)

- [ ] Doğru kişiyi bul: basın/medya sorumlusu veya dijital işlerden sorumlu yönetici (kulüp sitesi → Kurumsal → Yönetim / İdari İşler)
- [ ] Mümkünse tanıdık üzerinden git: Atatürk Üniversitesi (bölüm hocaları, ATA Teknokent), kulüple bağı olan biri
- [ ] Kısa e-posta + 60 sn video linki ile randevu iste; telefonla takip et
- [ ] Hedef: Mart 2027'nin ilk iki haftası

## Faz 4 — Kulüp "evet" derse (resmileşme)

- [ ] Yazılı anlaşma: kodun mülkiyeti, bakım kapsamı, süre, ücret/kredi
- [ ] Marka/logo kullanım izni yazılı alınsın; "konsept" etiketi kaldırılsın
- [ ] Apple Developer (Organization, D-U-N-S gerekli) ve Google Play hesapları **kulüp adına**
- [ ] Veri: TheSportsDB ücretli plan veya lisanslı bir sağlayıcı (canlı skor/maç olayları); lisans koşulları kontrol edilsin
- [ ] KVKK: aydınlatma metni, gizlilik politikası; kullanıcı hesabı eklenecekse açık rıza
- [ ] Firebase Blaze planı (Cloud Functions ile otomatik maç bildirimleri için)
- [ ] Store yayını, crash raporlama (Crashlytics), analitik
- [ ] Sonraki sürümler: canlı maç anlatımı, anketler ("maçın oyuncusu"), Erzurumspor kredi kartı/üyelik entegrasyonları, mağaza entegrasyonu

## Kulüp "hayır" derse

Emek boşa gitmez: README'yi "konsept uygulama" olarak bırak, videoyu ve ekran görüntülerini portföye ve CV'ye ekle (store'a kulüp logosuyla yükleme).

---

## Başarı ölçütleri (görüşmeye hazır mı?)

- [ ] Uygulama 3 dakikalık gezintide hiç boş ekran / çalışmayan buton göstermiyor
- [ ] Tüm veriler gerçek ve güncel (Süper Lig, güncel kadro, son haberler)
- [ ] Kulüp sitesine girilen bir haberi en geç 10 dakika içinde uygulamada gösterebiliyorum (yeni açılışta hemen)
- [ ] Bir bildirimi canlı olarak telefona gönderebiliyorum
- [ ] Video, teklif PDF'i ve test linkleri hazır
