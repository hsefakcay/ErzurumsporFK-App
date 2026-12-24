# Erzurumspor FK Mobil Uygulaması — Yol Haritası

> Hedef: Kulüp yöneticilerine **yüz yüze gösterilebilecek**, gerçek veriyle çalışan, "bunu yarın yayına alabiliriz" dedirtecek bir demo hazırlamak.
> Hazırlayan: Hüseyin Sefa Akçay · Son güncelleme: 24 Aralık 2026

## Zaman çerçevesi

| Dönem | Odak | Haftalık süre |
|---|---|---|
| 10 Ara – 31 Oca 2027 | Faz 0 → Faz 3 (demo + sunum paketi) | 4–6 saat |
| 1 – 28 Şub 2027 | **Proje dondurulur** (YÖKDİL/1 sınavı 28 Şubat) — sadece kulüpten randevu talebi | 0–1 saat |
| Mart 2027 başı | Fiziksel görüşme | — |
| Görüşme sonrası | Faz 4 (resmileşme) — yalnızca kulüp "evet" derse | — |

Kural: Bir faz bitmeden sonrakine geçme. Her fazın sonunda `git commit` + `git push`.

---

## Mevcut durum (24 Aralık 2026 itibarıyla)

**Hazır olanlar**
- Ana sayfa: sıradaki maç / maç sonucu, öne çıkan haber, son haberler
- Haberler: kulüp sitesinden canlı; detay, paylaşma, kategori filtresi, sayfalama
- Fikstür (gelecek maçlar) ve puan durumu: TheSportsDB, lig/sezon dinamik
- Kadro: 2026-27 futbolcular, teknik kadro, destek ekibi (Firestore)
- Mağaza (2026-27 formaları), Passo kombine linki, duvar kağıtları, Yönetim Kurulu, Tesisler, Hakkımızda, iletişim/sosyal medya
- Uygulama ikonu, gerçek iPhone'da release kurulumu, model/repository testleri ve ilk widget testleri

**Eksikler (24 Aralık incelemesi, önem sırasıyla)**
1. ~~Oynanmış maçlar hiçbir yerde yok~~ — Fikstür sayfasına Sonuçlar sekmesi eklendi.
2. ~~İnternetsiz çalışmıyor~~ — son görülen veriler diskten gösteriliyor.
3. **Ana sayfa, fikstür ve kadro yenilenmiyor.** Aşağı çekerek yenileme ve "Tekrar dene" yok; uygulama açık kalırsa eski skor ekranda duruyor.
4. **Android gerçek cihazda denenmedi.** Emülatörde (Android 17) ana ekranlar çalışıyor (24 Aralık).
5. ~~Kuruluş yılı çelişkili~~ — açılış ekranındaki 1968 kaldırıldı. Kulüp de tutarsız: sitesi 24 Mart 1972 diyor, eski armada 1968 yazıyor. Görüşmede sorulmalı.
6. **Duvar kağıtları:** 4 yeni görsel eklendi, kaynakları düşük çözünürlüklü (756×1344); büyük boyutları indirilince yeniden üretilmeli.
7. **Mağaza görselleri kırılgan:** adresler elle yazılı; mağaza dosya adını değiştirince (24 Aralık'ta oldu) görseller kayboluyor. Görüşmeden önce kontrol edilmeli.
8. **Kulüp sitesi seyrek güncelleniyor** (son haber 24 Kasım 2026); öne çıkan haber görüşmede eski kalabilir.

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
- [x] **Güncel Süper Lig kadrosu.** Görseller kulüp sitesinden doğrudan çekilir; Firebase Storage'a taşınmaz (karar: 12 Aralık 2026 — kulüp içeriği tek kaynaktan, ek maliyet ve senkron yükü olmadan)
- [x] Drawer'daki boş sayfalar: Yönetim Kurulu, Tesisler (Yüksek İrtifa Kamp Merkezi dahil) — kulüp sitesinden canlı. Başarılar için sitede kaynak yok, menüden kaldırıldı
- [x] **Maç sonuçları:** Fikstür sayfasında Sonuçlar sekmesi (lig + kupa). Oynanmış maçlar uygulamayla gelir (`assets/data/results.json`), yenileri telefonda birikir. Görüşmeden önce `node tool/sportsdb/update_results.mjs` ile dosyayı güncelle
- [ ] **Yenileme:** ana sayfa, fikstür ve kadroda aşağı çekerek yenileme + "Tekrar dene"; uygulamaya dönünce ve maç saatinde skor kendiliğinden yenilensin
- [x] **İnternetsiz açılış:** son haberler, fikstür, sonuçlar, puan durumu ve kadro diskten gösterilir, üstte "Çevrimdışı" şeridi çıkar
- [x] Yazı tipleri uygulamaya gömüldü (`assets/fonts`), `google_fonts` paketi kaldırıldı
- [ ] **Android kontrolü:** emülatörde derleme, sekmeler, adaptive ikon, galeriye kaydetme ve menüde geri tuşu tamam (24 Aralık). Kalan: gerçek telefonda release sürümle baştan sona gezinti
- [x] **Bilgi doğruluğu:** kuruluş yılı çelişkisi giderildi (yıl yalnızca Hakkımızda'da, kulüp sitesindeki gibi 1972). Uygulama adı iki platformda "Erzurumspor"

## Faz 2 — Demoyu güçlendiren eklemeler (vakit kalırsa, sırayla)

- [ ] **Bilet sayfası:** Passo kombine + Passolig rehberleri (maç bileti, kombine, bilet transferi, SSS, Erzurumspor kredi kartı) — kulüp sitesindeki linkler
- [ ] **Duvar kağıtları:** 6 adet, WebP (`assets/images/wallpapers`); eski logolu olan kaldırıldı. Yenileri `design/wallpapers` içine konup `tool/wallpapers/build.sh` ile üretilir (gerçek logo eklenir, 1440×3120). Kalan: en az 2 görsel daha, 4 yeni görselin yüksek çözünürlüklü kaynakları (şu an 756×1344), "stadyum" fotoğrafının kullanım hakkı
- [ ] **Takvime ekle / maçı paylaş** butonları
- [ ] **Maç detay sayfası (sade):** skor, stat, tarih, iki takımın puan durumundaki yeri, ilgili haberler. Ücretsiz API gol, kart, kadro ve istatistik vermiyor (24 Aralık'ta denendi)
- [ ] Futbol Okulları: başvuru sayfasına link
- [x] Açılış ekranı: native ekran (Android/iOS) animasyonlu splash ile aynı kareden başlar, animasyon ~3,7 sn'den ~2,8 sn'ye indi
- [x] Mağaza: mock ürünler yerine erzurumsporfkstore.org'a derin linkli öne çıkan ürünler (2026-27 formaları)

## Faz 3 — Sunum paketi (1 hafta, en geç 31 Ocak)

- [ ] **Test sürümleri:** Android APK. iOS'ta ücretsiz hesapla kurulum 7 gün geçerli, bu yüzden görüşmeden hemen önce yeniden kurulmalı. TestFlight istenirse Apple Developer hesabı (99 $/yıl) ve yeni bundle ID gerekir
- [ ] **Tanıtım videosu (60 sn):** açılış → sıradaki maç → haber → sonuçlar/puan durumu → kadro → bilet → mağaza
- [ ] **"Kulüp onaylarsa" sayfası:** gol bildirimi ve Maç Günü ekranı görselleri, "planlanan özellik" etiketiyle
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
- [ ] **Push bildirimleri (FCM)** (karar: 24 Aralık 2026 — görüşme sonrasına bırakıldı): `mac`, `haber`, `transfer`, `bilet` konuları, kullanıcı seçer. Gönderim ücretsiz; iPhone için Apple Developer hesabı şart
- [ ] **Maç Günü ekranı:** uygulama içinde görevli girişi (Firebase Auth, `admin` yetkisi); gol / rakip gol / devre / maç bitti / golü iptal et. Firestore'a yazar, Cloud Functions bildirimi gönderir, ana sayfada anlık skor gösterilir. Firestore kuralları genişletilmeli, Blaze planı gerekir
- [ ] Otomatik canlı skor istenirse: TheSportsDB 9–20 $/ay, 2 dakikada bir güncellenir; Süper Lig kapsamı ve lisans önce doğrulansın
- [ ] Yönetim paneli: haber, yönetim ve tesisler zaten kulüp sitesinden geliyor; yalnızca kadro için gerekirse
- [ ] Kalıcı bundle ID / applicationId (`com.example` mağazada kabul edilmez), Firebase kaydı ve Android release imzası
- [ ] Erişilebilirlik (ekran okuyucu etiketleri, büyük yazı), gerekirse İngilizce dil desteği
- [ ] Store yayını, crash raporlama (Crashlytics), analitik
- [ ] Sonraki sürümler: canlı maç anlatımı, anketler ("maçın oyuncusu"), Erzurumspor kredi kartı/üyelik entegrasyonları, mağaza entegrasyonu

## Kulüp "hayır" derse

Emek boşa gitmez: README'yi "konsept uygulama" olarak bırak, videoyu ve ekran görüntülerini portföye ve CV'ye ekle (store'a kulüp logosuyla yükleme).

---

## Başarı ölçütleri (görüşmeye hazır mı?)

- [ ] Uygulama 3 dakikalık gezintide hiç boş ekran / çalışmayan buton göstermiyor
- [ ] Tüm veriler gerçek ve güncel (Süper Lig, güncel kadro, son haberler)
- [ ] Kulüp sitesine girilen bir haberi en geç 10 dakika içinde uygulamada gösterebiliyorum (yeni açılışta hemen)
- [ ] Uçak modunda açıldığında son kaydedilen veriler görünüyor
- [ ] Aynı gezinti hem iPhone'da hem Android'de sorunsuz
- [ ] Video, teklif PDF'i ve test linkleri hazır
