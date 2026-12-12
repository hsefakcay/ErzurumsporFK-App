import 'package:erzurumsporfk/domain/models/match.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/sportsdb_fixtures.dart';

void main() {
  group('Match.fromSportsDbJson', () {
    test('temel alanları parse eder', () {
      final match = Match.fromSportsDbJson(sportsDbEvent());

      expect(match.id, '1001');
      expect(match.homeTeamShort, 'ERZ');
      expect(match.awayTeamShort, 'KAS');
      expect(match.week, 15);
      expect(match.isHome, isTrue);
      expect(match.status, MatchStatus.upcoming);
      expect(match.leagueDisplayName, 'Trendyol Süper Lig');
    });

    test('UTC timestamp\'i yerel saate çevirir', () {
      final match = Match.fromSportsDbJson(sportsDbEvent(timestamp: '2026-12-13 13:00:00'));
      expect(match.matchDate, DateTime.utc(2026, 12, 13, 13).toLocal());
    });

    test('timestamp yoksa önce yerel saat alanlarını kullanır', () {
      final match = Match.fromSportsDbJson(sportsDbEvent(timestamp: null));
      expect(match.matchDate, DateTime(2026, 12, 13, 16));
    });

    test('timestamp ve yerel saat yoksa strTime alanına düşer', () {
      final match = Match.fromSportsDbJson(sportsDbEvent(timestamp: null, timeLocal: null));
      expect(match.matchDate, DateTime(2026, 12, 13, 13));
    });

    test('API kısa durum kodlarını tanır', () {
      expect(Match.parseStatus('FT'), MatchStatus.finished);
      expect(Match.parseStatus('AET'), MatchStatus.finished);
      expect(Match.parseStatus('PEN'), MatchStatus.finished);
      expect(Match.parseStatus('Match Finished'), MatchStatus.finished);
      expect(Match.parseStatus('1H'), MatchStatus.live);
      expect(Match.parseStatus('HT'), MatchStatus.live);
      expect(Match.parseStatus('2H'), MatchStatus.live);
      expect(Match.parseStatus('NS'), MatchStatus.upcoming);
      expect(Match.parseStatus('PST'), MatchStatus.upcoming);
      expect(Match.parseStatus(null), MatchStatus.upcoming);
    });

    test('FT durumundaki maç bitmiş sayılır (12 Aralık hatası)', () {
      final match = Match.fromSportsDbJson(
        sportsDbEvent(status: 'FT', homeScore: '0', awayScore: '1'),
      );
      expect(match.status, MatchStatus.finished);
    });

    test('yerel saati boş gelen oynanmamış maçın saati kesinleşmemiş sayılır', () {
      // 17. hafta: API tüm maçları 12:00 UTC ve boş strTimeLocal ile döndürüyor.
      final placeholder = Match.fromSportsDbJson(
        sportsDbEvent(timestamp: '2027-01-17T12:00:00', timeLocal: null),
      );
      expect(placeholder.isTimeConfirmed, isFalse);

      final announced = Match.fromSportsDbJson(sportsDbEvent());
      expect(announced.isTimeConfirmed, isTrue);
    });

    test('biten maçın saati her zaman kesin sayılır', () {
      final match = Match.fromSportsDbJson(
        sportsDbEvent(status: 'FT', homeScore: '0', awayScore: '1', timeLocal: null),
      );
      expect(match.isTimeConfirmed, isTrue);
    });

    test('isOnSameDayAs yerel takvim gününe bakar', () {
      final match = Match.fromSportsDbJson(sportsDbEvent(timestamp: null));
      expect(match.isOnSameDayAs(DateTime(2026, 12, 13, 23, 59)), isTrue);
      expect(match.isOnSameDayAs(DateTime(2026, 12, 14)), isFalse);
    });

    test('biten maçın skorunu ve durumunu okur', () {
      final match = Match.fromSportsDbJson(
        sportsDbEvent(status: 'Match Finished', homeScore: '2', awayScore: '1'),
      );
      expect(match.status, MatchStatus.finished);
      expect(match.homeScore, 2);
      expect(match.awayScore, 1);
    });
  });
}
