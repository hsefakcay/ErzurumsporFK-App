import 'package:erzurumsporfk/domain/models/news_article.dart';
import 'package:erzurumsporfk/presentation/pages/news_detail/news_detail_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

NewsArticle _article({
  String? content = 'Birinci paragraf.\n\nİkinci paragraf.',
  String timeAgo = '',
  String? sourceUrl,
}) => NewsArticle(
  id: '1',
  title: 'Şampiyon Erzurumspor FK!',
  category: 'Kulüp',
  imageUrl: '',
  content: content,
  timeAgo: timeAgo,
  publishedAt: DateTime(2026, 4, 19),
  sourceUrl: sourceUrl,
);

const _url = 'https://erzurumsporfk.org/2026/11/24/saglik-bilgilendirmesi/';

void main() {
  // Testlerde fontlar ağdan indirilmez; varsayılan font kullanılır.
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  group('NewsDetailPage.shareText', () {
    test('başlık, özet ve uygulama adını içerir', () {
      final text = NewsDetailPage.shareText(_article());
      expect(text, startsWith('Şampiyon Erzurumspor FK!'));
      expect(text, contains('Birinci paragraf.'));
      expect(text, contains('konsept'));
    });

    test('uzun içeriği 200 karakterde keser', () {
      final text = NewsDetailPage.shareText(_article(content: 'a' * 500));
      expect(text, contains('${'a' * 200}…'));
      expect(text, isNot(contains('a' * 201)));
    });

    test('kaynak linki varsa paylaşılan metne ekler', () {
      expect(NewsDetailPage.shareText(_article(sourceUrl: _url)), contains(_url));
    });

    test('içerik yoksa özet satırı eklemez', () {
      final text = NewsDetailPage.shareText(_article(content: ''));
      expect(text.split('\n\n'), hasLength(2));
    });
  });

  group('NewsDetailPage.dateLabel', () {
    test('listedeki hazır tarih metnini öncelikli gösterir', () {
      expect(NewsDetailPage.dateLabel(_article(timeAgo: '14 Nisan 2026')), '14 Nisan 2026');
    });

    test('hazır metin yoksa publishedAt tarihini biçimlendirir', () {
      expect(NewsDetailPage.dateLabel(_article()), '19 Nisan 2026');
    });
  });

  group('NewsDetailPage', () {
    Future<void> pump(WidgetTester tester, NewsArticle article) => tester.pumpWidget(
      MaterialApp(
        home: NewsDetailPage(article: article, heroTag: 'test'),
      ),
    );

    testWidgets('başlık, kategori, tarih ve paragrafları gösterir', (tester) async {
      await pump(tester, _article());

      expect(find.text('Şampiyon Erzurumspor FK!'), findsOneWidget);
      expect(find.text('KULÜP'), findsOneWidget);
      expect(find.text('19 Nisan 2026'), findsOneWidget);
      expect(find.text('Birinci paragraf.'), findsOneWidget);
      expect(find.text('İkinci paragraf.'), findsOneWidget);
      expect(find.byTooltip('Paylaş'), findsOneWidget);
    });

    testWidgets('içerik boşsa bilgi mesajı gösterir', (tester) async {
      await pump(tester, _article(content: ''));
      expect(find.text('Bu haber için ayrıntılı içerik bulunmuyor.'), findsOneWidget);
    });

    testWidgets('kaynak linki varsa kulüp sitesi butonunu gösterir', (tester) async {
      await pump(tester, _article(content: '', sourceUrl: _url));
      expect(find.text('Kulüp sitesinde görüntüle'), findsOneWidget);
      expect(find.text('Bu haberin fotoğrafları ve ayrıntıları kulüp sitesinde.'), findsOneWidget);
    });

    testWidgets('kaynak linki yoksa kulüp sitesi butonunu göstermez', (tester) async {
      await pump(tester, _article());
      expect(find.text('Kulüp sitesinde görüntüle'), findsNothing);
    });
  });
}
