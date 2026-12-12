import 'dart:convert';

import 'package:erzurumsporfk/data/repositories/wordpress_news_repository.dart';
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
}
