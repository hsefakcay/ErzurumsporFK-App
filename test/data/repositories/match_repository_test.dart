import 'dart:convert';

import 'package:erzurumsporfk/data/repositories/match_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../fixtures/sportsdb_fixtures.dart';

MatchRepository _repo(Map<String, Object?> responsesByEndpoint, {int statusCode = 200}) {
  return MatchRepository(
    client: MockClient((request) async {
      final endpoint = request.url.pathSegments.last;
      final body = responsesByEndpoint[endpoint];
      return http.Response.bytes(
        utf8.encode(jsonEncode(body ?? {})),
        statusCode,
        headers: {'content-type': 'application/json'},
      );
    }),
  );
}

void main() {
  group('MatchRepository', () {
    test('gelecek maçları parse eder', () async {
      final repo = _repo({
        'eventsnext.php': {
          'events': [sportsDbEvent(idEvent: '1'), sportsDbEvent(idEvent: '2')],
        },
      });

      final matches = await repo.getUpcomingMatches();
      expect(matches.map((m) => m.id), ['1', '2']);
      expect((await repo.getNextMatch())?.id, '1');
    });

    test('etkinlik yoksa boş liste ve null döner', () async {
      final repo = _repo({
        'eventsnext.php': {'events': null},
      });
      expect(await repo.getUpcomingMatches(), isEmpty);
      expect(await repo.getNextMatch(), isNull);
    });

    test('HTTP hatasında boş liste döner', () async {
      final repo = _repo({}, statusCode: 500);
      expect(await repo.getLastMatches(), isEmpty);
    });

    test('lig bilgisini gelecek maçlardan alır', () async {
      final repo = _repo({
        'eventsnext.php': {
          'events': [sportsDbEvent()],
        },
      });
      final info = await repo.getLeagueInfo();
      expect(info?.leagueId, '4339');
      expect(info?.season, '2026-2027');
    });

    test('gelecek maç yoksa lig bilgisini son maçlardan alır', () async {
      final repo = _repo({
        'eventsnext.php': {'events': null},
        'eventslast.php': {
          'results': [
            sportsDbEvent(idLeague: '4676', league: 'Turkish 1. Lig', season: '2025-2026'),
          ],
        },
      });
      final info = await repo.getLeagueInfo();
      expect(info?.leagueId, '4676');
      expect(info?.displayName, 'Trendyol 1. Lig');
    });
  });
}
