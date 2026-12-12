import 'package:erzurumsporfk/domain/models/news_article.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/wordpress_fixtures.dart';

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

  group('NewsArticle.fromWordPressJson', () {
    test('başlık, içerik, tarih ve kaynak linkini çözer', () {
      final article = NewsArticle.fromWordPressJson(
        wordPressPost(title: 'Erzurumspor&#8217;umuza hoş geldin'),
      );

      expect(article.id, '44869');
      expect(article.title, 'Erzurumspor’umuza hoş geldin');
      expect(article.content, 'Birinci paragraf.\nİkinci paragraf.');
      expect(article.publishedAt, DateTime.utc(2026, 11, 24, 12, 38, 35).toLocal());
      expect(article.timeAgo, '24 Kasım 2026');
      expect(article.sourceUrl, 'https://erzurumsporfk.org/2026/11/24/saglik-bilgilendirmesi/');
      expect(article.isFeatured, isFalse);
    });

    test('mobil için large boyutlu görseli seçer, yoksa orijinaline düşer', () {
      expect(NewsArticle.fromWordPressJson(wordPressPost()).imageUrl, endsWith('/large.png'));
      expect(
        NewsArticle.fromWordPressJson(
          wordPressPost(media: {'source_url': 'https://site/full.png'}),
        ).imageUrl,
        'https://site/full.png',
      );
      expect(NewsArticle.fromWordPressJson(wordPressPost(media: null)).imageUrl, isEmpty);
    });

    test('birden çok kategoride en belirleyici olanı seçer', () {
      expect(
        NewsArticle.wordPressCategory(['Kulüp haberleri', 'Transfer Haberleri', 'BİLGİ']),
        'Transfer',
      );
      expect(
        NewsArticle.wordPressCategory(['Basın Açıklamaları', 'Sağlık Raporu']),
        'Sağlık Raporu',
      );
      expect(NewsArticle.wordPressCategory(['Maç Haberleri', 'Maç Resimleri']), 'Maç');
      expect(NewsArticle.wordPressCategory(['Antrenman Haberleri']), 'Antrenman');
      expect(NewsArticle.wordPressCategory(['Kulüp haberleri', 'BİLGİ']), 'Kulüp');
      expect(NewsArticle.wordPressCategory([]), 'Kulüp');
    });
  });
}
