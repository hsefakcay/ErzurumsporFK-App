import 'package:erzurumsporfk/domain/models/news_article.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NewsArticle.fromJson', () {
    test('eksik alanlar için varsayılan değerleri kullanır', () {
      final article = NewsArticle.fromJson({}, 'id-1');

      expect(article.id, 'id-1');
      expect(article.title, 'Başlıksız Haber');
      expect(article.category, 'Genel');
      expect(article.publishedAt, isNull);
      expect(article.isFeatured, isFalse);
    });

    test('publishedAt alanını DateTime, int ve String olarak kabul eder', () {
      final date = DateTime(2026, 4, 19);

      expect(NewsArticle.fromJson({'publishedAt': date}, 'a').publishedAt, date);
      expect(
        NewsArticle.fromJson({'publishedAt': date.millisecondsSinceEpoch}, 'b').publishedAt,
        date,
      );
      expect(NewsArticle.fromJson({'publishedAt': '2026-04-19'}, 'c').publishedAt, date);
    });

    test('isFeatured alanını okur', () {
      expect(NewsArticle.fromJson({'isFeatured': true}, 'x').isFeatured, isTrue);
    });
  });
}
