import 'dart:convert';

import 'package:erzurumsporfk/core/constants/app_constants.dart';
import 'package:erzurumsporfk/data/repositories/standings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('StandingsRepository', () {
    late Uri lastRequest;

    StandingsRepository repo(Object body, {int statusCode = 200}) {
      return StandingsRepository(
        client: MockClient((request) async {
          lastRequest = request.url;
          return http.Response.bytes(
            utf8.encode(jsonEncode(body)),
            statusCode,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
    }

    test('lig ve sezonu sorgu parametresi olarak gönderir', () async {
      await repo({'table': []}).getStandings(leagueId: '4339', season: '2026-2027');
      expect(lastRequest.queryParameters, {'l': '4339', 's': '2026-2027'});
    });

    test('lig verilmezse yedek lig ID\'sini kullanır', () async {
      await repo({'table': []}).getStandings();
      expect(lastRequest.queryParameters, {'l': SportsDbApi.fallbackLeagueId});
    });

    test('tabloyu parse eder', () async {
      final standings = await repo({
        'table': [
          {'intRank': '1', 'strTeam': 'Erzurumspor', 'intPoints': '30'},
        ],
      }).getStandings();
      expect(standings.single.teamName, 'Erzurumspor');
    });

    test('tablo null ise boş liste döner', () async {
      expect(await repo({'table': null}).getStandings(), isEmpty);
    });

    test('HTTP hatasında exception fırlatır', () async {
      expect(repo({}, statusCode: 500).getStandings(), throwsException);
    });
  });
}
