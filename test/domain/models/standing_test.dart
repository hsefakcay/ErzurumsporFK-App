import 'package:erzurumsporfk/domain/models/standing.dart';
import 'package:flutter_test/flutter_test.dart';

Standing _standing({String team = 'Erzurumspor', String? description}) => Standing.fromJson({
  'intRank': '1',
  'strTeam': team,
  'strDescription': description,
  'intPoints': '30',
});

void main() {
  group('Standing.zone', () {
    final cases = <String?, StandingZone>{
      'Promotion - Champions League (League phase)': StandingZone.championsLeague,
      'Promotion - Europa League (Qualification)': StandingZone.europe,
      'Promotion - Conference League (Qualification)': StandingZone.europe,
      'Promotion': StandingZone.promotion,
      'Promotion Playoff': StandingZone.promotionPlayoff,
      'Qualification Playoff': StandingZone.qualificationPlayoff,
      'Relegation': StandingZone.relegation,
      null: StandingZone.none,
      '': StandingZone.none,
    };

    cases.forEach((description, zone) {
      test('"$description" → $zone', () {
        expect(_standing(description: description).zone, zone);
      });
    });
  });

  test('isErzurumspor takım adına göre çalışır', () {
    expect(_standing().isErzurumspor, isTrue);
    expect(_standing(team: 'Kasımpaşa').isErzurumspor, isFalse);
  });

  test('sayısal alanları parse eder', () {
    final standing = _standing();
    expect(standing.rank, 1);
    expect(standing.points, 30);
  });
}
