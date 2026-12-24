import 'package:erzurumsporfk/domain/models/news_article.dart';
import 'package:erzurumsporfk/domain/models/news_page.dart';
import 'package:erzurumsporfk/domain/repositories/repositories.dart';
import 'package:erzurumsporfk/presentation/pages/all_news/all_news_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

NewsArticle _article(String id, {String category = 'Kulüp'}) => NewsArticle(
  id: id,
  title: 'Haber $id',
  category: category,
  imageUrl: '',
  timeAgo: '15 Aralık 2026',
  publishedAt: null,
);

/// Her çağrıyı kaydeden sahte repository. [pages] (kategori, sayfa) → sonuç; [fail] hata verdirir.
class _FakeNewsRepository implements INewsRepository {
  final Map<(String?, int), NewsPage> pages;
  bool fail;
  final List<(String?, int)> calls = [];

  _FakeNewsRepository(this.pages, {this.fail = false});

  @override
  Future<NewsPage> getNewsPage({int page = 1, String? category}) async {
    calls.add((category, page));
    if (fail) throw Exception('ağ yok');
    return pages[(category, page)] ?? NewsPage.empty;
  }

  @override
  Future<NewsArticle?> getFeaturedNews() async => null;

  @override
  Future<List<NewsArticle>> getLatestNews() async => [];
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> pump(WidgetTester tester, INewsRepository repository) async {
    await tester.pumpWidget(MaterialApp(home: AllNewsPage(newsRepository: repository)));
    await tester.pumpAndSettle();
  }

  testWidgets('ilk sayfayı ve kategori filtrelerini gösterir', (tester) async {
    final repository = _FakeNewsRepository({
      (null, 1): NewsPage(articles: [_article('1'), _article('2')], hasMore: false),
    });
    await pump(tester, repository);

    expect(find.text('Haber 1'), findsOneWidget);
    expect(find.text('Tümü'), findsOneWidget);
    expect(find.text('Transfer'), findsOneWidget);
    expect(repository.calls, [(null, 1)]);
  });

  testWidgets('kategoriye dokununca o kategorinin ilk sayfasını ister', (tester) async {
    final repository = _FakeNewsRepository({
      (null, 1): NewsPage(articles: [_article('1')], hasMore: false),
      ('Transfer', 1): NewsPage(articles: [_article('9', category: 'Transfer')], hasMore: false),
    });
    await pump(tester, repository);

    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();

    expect(repository.calls.last, ('Transfer', 1));
    expect(find.text('Haber 9'), findsOneWidget);
    expect(find.text('Haber 1'), findsNothing);
  });

  testWidgets('aşağı kaydırınca sonraki sayfayı ekler', (tester) async {
    final repository = _FakeNewsRepository({
      (null, 1): NewsPage(articles: [for (var i = 1; i <= 20; i++) _article('$i')], hasMore: true),
      (null, 2): NewsPage(articles: [_article('21')], hasMore: false),
    });
    await pump(tester, repository);

    // Kategori çubuğu da kaydırılabilir; haber listesi dikey olan son Scrollable.
    await tester.scrollUntilVisible(
      find.text('Haber 21'),
      500,
      scrollable: find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      ),
    );
    await tester.pumpAndSettle();

    expect(repository.calls, [(null, 1), (null, 2)]);
    expect(find.text('Haber 21'), findsOneWidget);
  });

  testWidgets('kategoride haber yoksa boş durum mesajı gösterir', (tester) async {
    final repository = _FakeNewsRepository({
      (null, 1): NewsPage(articles: [_article('1')], hasMore: false),
    });
    await pump(tester, repository);

    await tester.tap(find.text('Maç'));
    await tester.pumpAndSettle();

    expect(find.text('"Maç" kategorisinde haber yok.'), findsOneWidget);
  });

  testWidgets('hatada "Tekrar dene" gösterir ve yeniden ister', (tester) async {
    final repository = _FakeNewsRepository({
      (null, 1): NewsPage(articles: [_article('1')], hasMore: false),
    }, fail: true);
    await pump(tester, repository);

    expect(find.text('Haberler yüklenemedi. İnternet bağlantını kontrol et.'), findsOneWidget);

    repository.fail = false;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();

    expect(find.text('Haber 1'), findsOneWidget);
    expect(repository.calls, hasLength(2));
  });
}
