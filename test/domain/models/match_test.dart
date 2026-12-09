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

    test('timestamp yoksa dateEvent/strTime alanlarını kullanır', () {
      final match = Match.fromSportsDbJson(sportsDbEvent(timestamp: null));
      expect(match.matchDate, DateTime(2026, 12, 13, 13));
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
