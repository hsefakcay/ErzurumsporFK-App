import 'dart:convert';

import 'package:erzurumsporfk/data/offline/results_archive.dart';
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
      // Bu haftanın maçı bitmiş olarak zaten geldi; hafta ayrıca istenmez.
      expect(firstCount, 2 + MatchRepository.roundsAhead);

      await repo.getLastMatches();
      await repo.getLeagueInfo();
      expect(api.requests.length, firstCount);

      now = now.add(MatchRepository.cacheDuration + const Duration(seconds: 1));
      await repo.getNextMatch();
      expect(api.requests.length, firstCount * 2);
    });

    test('maç başlamış olabilecekse güncel skor için haftayı da ister', () async {
      Future<bool> asksForRound15(DateTime now) async {
        final api = _decemberApi()
          ..responses['eventsnext.php'] = {
            'events': [
              sportsDbEvent(idEvent: '15', status: 'NS', timestamp: '2026-12-13T13:00:00'),
            ],
          };
        await MatchRepository(client: api.client, now: () => now).getUpcomingMatches();
        return api.requests.any((uri) => uri.queryParameters['r'] == '15');
      }

      expect(await asksForRound15(DateTime.utc(2026, 12, 13, 14)), isTrue);
      expect(await asksForRound15(DateTime.utc(2026, 12, 10)), isFalse);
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

  group('MatchRepository.getResults', () {
    Map<String, dynamic> finished(int round, String date) => sportsDbEvent(
      idEvent: 'lig$round',
      status: 'FT',
      round: '$round',
      timestamp: '${date}T13:00:00',
      homeScore: '1',
      awayScore: '0',
    );
    Map<String, dynamic> cup(String id, String date, {String status = 'FT'}) => sportsDbEvent(
      idEvent: id,
      status: status,
      round: '0',
      idLeague: '4960',
      league: 'Turkish Cup',
      timestamp: '${date}T13:00:00',
      homeScore: '6',
      awayScore: '0',
    );

    /// 24 Aralık 2026'ya benzer durum: son maç kupada, sıradaki maç 4. hafta.
    _FakeApi api() => _FakeApi({
      'eventsnext.php': {
        'events': [sportsDbEvent(idEvent: 'lig4', status: 'NS', round: '4')],
      },
      'eventslast.php': {
        'results': [cup('kupa-son', '2026-12-23')],
      },
      'eventsround.php#1': {
        'events': [finished(1, '2026-08-16')],
      },
      'eventsround.php#2': {
        'events': [finished(2, '2026-08-21')],
      },
      'eventsround.php#3': {
        'events': [finished(3, '2026-08-28')],
      },
    });

    /// Uygulamayla gelen başlangıç kaydı.
    ResultsArchive seeded() =>
        ResultsArchive(seed: () async => jsonEncode({'kupa-ilk': cup('kupa-ilk', '2026-08-18')}));

    test('lig ve kupa sonuçlarını en yeniden eskiye sıralar', () async {
      final results = await MatchRepository(
        client: api().client,
        archive: seeded(),
      ).getResults(roundCount: 8);

      expect(results.matches.map((m) => m.id), ['kupa-son', 'lig3', 'lig2', 'kupa-ilk', 'lig1']);
      expect(results.hasMore, isFalse);
      expect(results.isComplete, isTrue);
    });

    test('istenen haftalardan eskisini göstermez, devamı olduğunu bildirir', () async {
      final results = await MatchRepository(
        client: api().client,
        archive: seeded(),
      ).getResults(roundCount: 2);

      // 3. ve 4. hafta istendi; ondan önceki kupa maçı da listede olmamalı.
      expect(results.matches.map((m) => m.id), ['kupa-son', 'lig3']);
      expect(results.hasMore, isTrue);
    });

    test('biten haftayı bir daha istemez', () async {
      final fake = api();
      final repo = MatchRepository(client: fake.client);

      await repo.getResults(roundCount: 8);
      await repo.getResults(roundCount: 8);

      expect(fake.requests.where((uri) => uri.queryParameters['r'] == '2'), hasLength(1));
    });

    test('alınamayan hafta varsa eksik olduğunu bildirir', () async {
      final fake = api()..responses.remove('eventsround.php#2');
      final results = await MatchRepository(client: fake.client).getResults(roundCount: 8);

      expect(results.isComplete, isFalse);
      expect(results.matches.map((m) => m.id), contains('lig3'));
    });

    test('API artık vermese de arşivdeki kupa maçını gösterir', () async {
      final archive = ResultsArchive();
      await MatchRepository(client: api().client, archive: archive).getResults(roundCount: 8);

      final later = api()..responses['eventslast.php'] = {'results': <Object>[]};
      final results = await MatchRepository(
        client: later.client,
        archive: archive,
      ).getResults(roundCount: 8);

      expect(results.matches.first.id, 'kupa-son');
    });

    test('sıradaki maç kupada olsa da lig bilgisi ligden gelir', () async {
      final fake = api()
        ..responses['eventsnext.php'] = {
          'events': [cup('kupa-siradaki', '2027-01-05', status: 'NS')],
        }
        ..responses['eventslast.php'] = {
          'results': [finished(3, '2026-08-28')],
        };

      expect((await MatchRepository(client: fake.client).getLeagueInfo())?.leagueId, '4339');
    });
  });
}
