import 'package:erzurumsporfk/domain/models/match.dart';
import 'package:erzurumsporfk/domain/models/match_spotlight.dart';
import 'package:flutter_test/flutter_test.dart';

Match _match(String id, DateTime date, MatchStatus status) => Match(
  id: id,
  homeTeam: 'Erzurumspor',
  homeTeamShort: 'ERZ',
  awayTeam: 'Kasımpaşa',
  awayTeamShort: 'KAS',
  matchDate: date,
  stadium: '',
  league: '',
  week: 15,
  status: status,
);

void main() {
  final finishedToday = _match('kasimpasa', DateTime(2026, 12, 12, 13, 30), MatchStatus.finished);
  final finishedLastWeek = _match('kocaeli', DateTime(2026, 12, 6, 13, 30), MatchStatus.finished);
  final next = _match('basaksehir', DateTime(2026, 12, 19, 16), MatchStatus.upcoming);

  group('MatchSpotlight.select', () {
    test('maç günü bitince gün boyunca sonucu gösterir', () {
      for (final now in [DateTime(2026, 12, 12, 15, 30), DateTime(2026, 12, 12, 23, 59)]) {
        final selected = MatchSpotlight.select(
          finished: [finishedToday, finishedLastWeek],
          upcoming: [next],
          now: now,
        );
        expect(selected?.id, 'kasimpasa');
      }
    });

    test('ertesi gün sıradaki maça geçer', () {
      final selected = MatchSpotlight.select(
        finished: [finishedToday],
        upcoming: [next],
        now: DateTime(2026, 12, 13, 0, 1),
      );
      expect(selected?.id, 'basaksehir');
    });

    test('maç günü, maç bitmeden önce sıradaki maçı gösterir', () {
      final today = _match('today', DateTime(2026, 12, 12, 13, 30), MatchStatus.upcoming);
      final selected = MatchSpotlight.select(
        finished: [finishedLastWeek],
        upcoming: [today, next],
        now: DateTime(2026, 12, 12, 10),
      );
      expect(selected?.id, 'today');
    });

    test('hiç maç yoksa null döner', () {
      expect(MatchSpotlight.select(finished: [], upcoming: [], now: DateTime(2026)), isNull);
    });
  });
}
