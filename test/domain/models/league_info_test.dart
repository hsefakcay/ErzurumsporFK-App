import 'package:erzurumsporfk/domain/models/league_info.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/sportsdb_fixtures.dart';

void main() {
  group('LeagueInfo.formatLeagueName', () {
    test('Süper Lig adlarını Türkçeleştirir', () {
      expect(LeagueInfo.formatLeagueName('Turkish Super Lig'), 'Trendyol Süper Lig');
    });

    test('1. Lig adlarını Türkçeleştirir', () {
      expect(LeagueInfo.formatLeagueName('Turkish 1. Lig'), 'Trendyol 1. Lig');
      expect(LeagueInfo.formatLeagueName('Turkish First League'), 'Trendyol 1. Lig');
    });

    test('bilinmeyen ligi olduğu gibi bırakır', () {
      expect(LeagueInfo.formatLeagueName('Friendly'), 'Friendly');
    });

    test('kupayı Türkçe adıyla gösterir', () {
      expect(LeagueInfo.formatLeagueName('Turkish Cup'), 'Türkiye Kupası');
    });
  });

  group('LeagueInfo görüntüleme', () {
    const info = LeagueInfo(leagueId: '4339', leagueName: 'Turkish Super Lig', season: '2026-2027');

    test('sezonu eğik çizgiyle gösterir', () {
      expect(info.displaySeason, '2026/2027');
    });

    test('başlık etiketini oluşturur', () {
      expect(info.headerLabel, '2026/2027 Trendyol Süper Lig');
    });
  });

  group('LeagueInfo.fromSportsDbJson', () {
    test('etkinlik JSON\'ından lig/sezon çıkarır', () {
      final info = LeagueInfo.fromSportsDbJson(sportsDbEvent());
      expect(info, isNotNull);
      expect(info!.leagueId, '4339');
      expect(info.season, '2026-2027');
    });

    test('eksik alan varsa null döner', () {
      expect(LeagueInfo.fromSportsDbJson(sportsDbEvent(season: '')), isNull);
    });
  });
}
