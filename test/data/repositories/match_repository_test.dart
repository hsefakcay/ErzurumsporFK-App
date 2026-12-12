import 'dart:convert';

import 'package:erzurumsporfk/data/repositories/match_repository.dart';
import 'package:erzurumsporfk/domain/models/match.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../fixtures/sportsdb_fixtures.dart';

/// Endpoint (ve hafta) bazında sahte yanıt veren istemci; atılan istekleri sayar.
class _FakeApi {
  final Map<String, Object?> responses;
  final List<Uri> requests = [];

  _FakeApi(this.responses);

  MockClient get client => MockClient((request) async {
    requests.add(request.url);
    final endpoint = request.url.pathSegments.last;
    final round = request.url.queryParameters['r'];
    final body = responses[round == null ? endpoint : '$endpoint#$round'];
    return http.Response.bytes(
      utf8.encode(jsonEncode(body ?? {})),
      200,
      headers: {'content-type': 'application/json'},
    );
  });
}

/// 12 Aralık 2026 durumu: Kasımpaşa maçı (15. hafta) bitti, sonraki haftalar oynanmadı.
_FakeApi _decemberApi() => _FakeApi({
  'eventsnext.php': {
    'events': [
      sportsDbEvent(idEvent: '15', status: 'FT', homeScore: '0', awayScore: '1', round: '15'),
    ],
  },
  'eventslast.php': {
    'results': [
      sportsDbEvent(idEvent: '14', status: 'FT', homeScore: '2', awayScore: '2', round: '14'),
    ],
  },
  'eventsround.php#15': {
    'events': [
      sportsDbEvent(idEvent: '15', status: 'FT', homeScore: '0', awayScore: '1', round: '15'),
      sportsDbEvent(
        idEvent: 'other',
        homeTeam: 'Eyüpspor',
        awayTeam: 'Galatasaray',
        idHomeTeam: '1',
        idAwayTeam: '2',
      ),
    ],
  },
  for (var round = 16; round <= 21; round++)
    'eventsround.php#$round': {
      'events': [
        sportsDbEvent(
          idEvent: '$round',
          status: 'NS',
          round: '$round',
          timestamp: '2026-12-${round + 3}T13:00:00',
        ),
      ],
    },
});

void main() {
  group('MatchRepository', () {
    test('biten maçı (FT) gelecek maçlara koymaz', () async {
      final repo = MatchRepository(client: _decemberApi().client);

      final upcoming = await repo.getUpcomingMatches();
      expect(upcoming.map((m) => m.id), isNot(contains('15')));
      expect(upcoming.every((m) => m.status != MatchStatus.finished), isTrue);
    });

    test('sıradaki maçı ve sonraki 5 maçı hafta bazlı sorgudan bulur', () async {
      final repo = MatchRepository(client: _decemberApi().client);

      final upcoming = await repo.getUpcomingMatches();
      expect(upcoming.map((m) => m.id), ['16', '17', '18', '19', '20', '21']);
      expect((await repo.getNextMatch())?.id, '16');
    });

    test('başka takımların maçlarını ayıklar', () async {
      final repo = MatchRepository(client: _decemberApi().client);
      final all = [...await repo.getUpcomingMatches(), ...await repo.getLastMatches()];
      expect(all.map((m) => m.id), isNot(contains('other')));
    });

    test('bitmiş maçları en yeniden eskiye, tekrarsız döndürür', () async {
      final repo = MatchRepository(client: _decemberApi().client);

      final last = await repo.getLastMatches();
      expect(last.map((m) => m.id), ['15', '14']);
      expect(last.first.homeScore, 0);
      expect(last.first.awayScore, 1);
    });

    test('lig bilgisini takım maçlarından alır', () async {
      final repo = MatchRepository(client: _decemberApi().client);
      final info = await repo.getLeagueInfo();
      expect(info?.leagueId, '4339');
      expect(info?.season, '2026-2027');
    });

    test('önbellek süresince API\'ye tekrar istek atmaz', () async {
      final api = _decemberApi();
      var now = DateTime(2026, 12, 12, 15);
      final repo = MatchRepository(client: api.client, now: () => now);

      await repo.getUpcomingMatches();
      final firstCount = api.requests.length;
      expect(firstCount, 2 + MatchRepository.roundsAhead + 1);

      await repo.getLastMatches();
      await repo.getLeagueInfo();
      expect(api.requests.length, firstCount);

      now = now.add(MatchRepository.cacheDuration + const Duration(seconds: 1));
      await repo.getNextMatch();
      expect(api.requests.length, firstCount * 2);
    });

    test('API hiç veri döndürmezse boş sonuç verir ve önbelleğe almaz', () async {
      final api = _FakeApi({});
      final repo = MatchRepository(client: api.client);

      expect(await repo.getUpcomingMatches(), isEmpty);
      expect(await repo.getNextMatch(), isNull);
      expect(await repo.getLeagueInfo(), isNull);
      final count = api.requests.length;

      await repo.getUpcomingMatches();
      expect(api.requests.length, greaterThan(count));
    });
  });
}
