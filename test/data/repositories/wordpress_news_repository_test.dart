import 'dart:convert';

import 'package:erzurumsporfk/core/constants/app_constants.dart';
import 'package:erzurumsporfk/data/repositories/wordpress_news_repository.dart';
import 'package:erzurumsporfk/domain/models/news_article.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../fixtures/wordpress_fixtures.dart';

void main() {
  group('WordPressNewsRepository', () {
    late List<Uri> requests;
    late DateTime now;

    WordPressNewsRepository repo(Object body, {int statusCode = 200}) {
      requests = [];
      now = DateTime(2026, 12, 12, 12);
      return WordPressNewsRepository(
        now: () => now,
        client: MockClient((request) async {
          requests.add(request.url);
          return http.Response.bytes(
            utf8.encode(jsonEncode(body)),
            statusCode,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
    }

    final posts = [
      wordPressPost(id: 3, title: 'En yeni haber'),
      wordPressPost(id: 2, title: 'İkinci haber'),
      wordPressPost(id: 1, title: 'Üçüncü haber'),
    ];

    test('en yeni haberi öne çıkarır, kalanları listeler', () async {
      final repository = repo(posts);

      expect((await repository.getFeaturedNews())?.title, 'En yeni haber');
      expect((await repository.getLatestNews()).map((a) => a.title), [
        'İkinci haber',
        'Üçüncü haber',
      ]);
    });

    test('görsel ve kategori bilgisini tek istekte ister', () async {
      await repo(posts).getLatestNews();

      expect(requests.single.queryParameters['_embed'], 'wp:term,wp:featuredmedia');
      expect(requests.single.queryParameters['_fields'], contains('_embedded'));
    });

    test('önbellek süresince tekrar istek atmaz, süre dolunca yeniler', () async {
      final repository = repo(posts);

      await repository.getFeaturedNews();
      await repository.getLatestNews();
      expect(requests, hasLength(1));

      now = now.add(WordPressNewsRepository.cacheDuration);
      await repository.getLatestNews();
      expect(requests, hasLength(2));
    });

    test('hata durumunda boş döner ve sonucu önbelleğe almaz', () async {
      final repository = repo({'code': 'rest_error'}, statusCode: 500);

      expect(await repository.getFeaturedNews(), isNull);
      expect(await repository.getLatestNews(), isEmpty);
      expect(requests, hasLength(2));
    });
  });

  group('WordPressNewsRepository.getNewsPage', () {
    late List<Uri> requests;

    WordPressNewsRepository repo({
      int statusCode = 200,
      String totalPages = '3',
      List<Map<String, dynamic>>? body,
    }) {
      requests = [];
      return WordPressNewsRepository(
        client: MockClient((request) async {
          requests.add(request.url);
          return http.Response.bytes(
            utf8.encode(jsonEncode(body ?? [wordPressPost(id: 7, title: 'Sayfadaki haber')])),
            statusCode,
            headers: {'content-type': 'application/json', 'x-wp-totalpages': totalPages},
          );
        }),
      );
    }

    test('istenen sayfayı sayfa boyutuyla ister', () async {
      final page = await repo().getNewsPage(page: 2);

      expect(page.articles.single.title, 'Sayfadaki haber');
      expect(requests.single.queryParameters['page'], '2');
      expect(requests.single.queryParameters['per_page'], '${ClubSiteApi.newsPageSize}');
      expect(requests.single.queryParameters.containsKey('categories'), isFalse);
    });

    test('kategoriyi sitedeki kategori kimliklerine çevirir', () async {
      await repo().getNewsPage(category: 'Maç');
      expect(requests.single.queryParameters['categories'], '5,10');
    });

    test('toplam sayfa sayısına göre devamı olup olmadığını söyler', () async {
      expect((await repo(totalPages: '3').getNewsPage(page: 2)).hasMore, isTrue);
      expect((await repo(totalPages: '3').getNewsPage(page: 3)).hasMore, isFalse);
    });

    test('son sayfadan sonrası (HTTP 400) boş ve devamsız döner', () async {
      final page = await repo(statusCode: 400).getNewsPage(page: 4);
      expect(page.articles, isEmpty);
      expect(page.hasMore, isFalse);
    });

    test('sunucu hatasında hata fırlatır', () async {
      expect(repo(statusCode: 500).getNewsPage(), throwsA(isA<http.ClientException>()));
    });

    test('bilinmeyen kategoride hata fırlatır', () async {
      expect(repo().getNewsPage(category: 'Basketbol'), throwsArgumentError);
    });

    test('uygulamadaki her kategorinin site karşılığı var', () {
      for (final category in NewsArticle.categories) {
        expect(ClubSiteApi.newsCategoryIds[category], isNotEmpty, reason: category);
      }
    });
  });
}
