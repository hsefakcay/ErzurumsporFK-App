import 'dart:convert';

import 'package:erzurumsporfk/core/constants/app_constants.dart';
import 'package:erzurumsporfk/data/repositories/wordpress_club_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../fixtures/club_site_fixtures.dart';

void main() {
  group('WordPressClubRepository', () {
    late List<Uri> requests;

    /// [pages]: slug → HTML. Listede olmayan sayfa için boş liste döner (WordPress davranışı).
    WordPressClubRepository repo(Map<String, String> pages, {int statusCode = 200}) {
      requests = [];
      return WordPressClubRepository(
        client: MockClient((request) async {
          requests.add(request.url);
          final html = pages[request.url.queryParameters['slug']];
          final body = html == null
              ? []
              : [
                  {
                    'content': {'rendered': html},
                  },
                ];
          return http.Response.bytes(
            utf8.encode(jsonEncode(body)),
            statusCode,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
    }

    test('yönetim kurulunu "yonetim" sayfasından okur', () async {
      final members = await repo({ClubSiteApi.boardPageSlug: boardPageHtml}).getBoardMembers();

      expect(members, hasLength(3));
      expect(requests.single.queryParameters, {'slug': 'yonetim', '_fields': 'content'});
    });

    test('tesisleri iki sayfadan sırayla okur', () async {
      final facilities = await repo({
        ClubSiteApi.clubFacilitiesPageSlug: clubFacilitiesPageHtml,
        ClubSiteApi.campCenterPageSlug: campCenterPageHtml,
      }).getFacilities();

      expect(facilities.map((f) => f.title), ['Kulüp Tesisleri', 'Yüksek İrtifa Kamp Merkezi']);
    });

    test('bulunamayan sayfayı atlar', () async {
      final facilities = await repo({
        ClubSiteApi.campCenterPageSlug: campCenterPageHtml,
      }).getFacilities();

      expect(facilities.map((f) => f.title), ['Yüksek İrtifa Kamp Merkezi']);
    });

    test('başarılı sonucu önbellekte tutar', () async {
      final repository = repo({ClubSiteApi.boardPageSlug: boardPageHtml});

      await repository.getBoardMembers();
      await repository.getBoardMembers();
      expect(requests, hasLength(1));
    });

    test('hatada boş döner ve sonraki çağrıda tekrar dener', () async {
      final repository = repo({ClubSiteApi.boardPageSlug: boardPageHtml}, statusCode: 500);

      expect(await repository.getBoardMembers(), isEmpty);
      await repository.getBoardMembers();
      expect(requests, hasLength(2));
    });
  });
}
