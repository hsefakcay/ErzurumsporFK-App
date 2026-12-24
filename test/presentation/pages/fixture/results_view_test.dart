import 'package:erzurumsporfk/domain/models/match.dart';
import 'package:erzurumsporfk/domain/models/match_results.dart';
import 'package:erzurumsporfk/domain/repositories/repositories.dart';
import 'package:erzurumsporfk/presentation/pages/fixture/widgets/results_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class _FakeMatchRepository implements IMatchRepository {
  final List<int> requested = [];
  MatchResults Function(int roundCount) answer;

  _FakeMatchRepository(this.answer);

  @override
  Future<MatchResults> getResults({required int roundCount}) async {
    requested.add(roundCount);
    return answer(roundCount);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Match _match(String home, String away, int homeScore, int awayScore, {bool cup = false}) => Match(
  id: '$home-$away',
  homeTeam: home,
  homeTeamShort: home.substring(0, 3).toUpperCase(),
  awayTeam: away,
  awayTeamShort: away.substring(0, 3).toUpperCase(),
  matchDate: DateTime(2026, 12, 23, 16),
  stadium: 'Stadyum',
  league: cup ? 'Turkish Cup' : 'Turkish Super Lig',
  week: cup ? 0 : 16,
  homeScore: homeScore,
  awayScore: awayScore,
  status: MatchStatus.finished,
);

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> pump(WidgetTester tester, IMatchRepository repository) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(child: ResultsView(matchRepository: repository)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets('skoru, haftayı ve Erzurumspor açısından sonucu gösterir', (tester) async {
    await pump(
      tester,
      _FakeMatchRepository(
        (_) => MatchResults(
          matches: [
            _match('Erzurumspor', 'Antalyaspor', 6, 0, cup: true),
            _match('Başakşehir', 'Erzurumspor', 1, 1),
            _match('Beşiktaş', 'Erzurumspor', 3, 0),
          ],
          hasMore: false,
          isComplete: true,
        ),
      ),
    );

    expect(find.text('6 - 0'), findsOneWidget);
    expect(find.text('Kupa'), findsOneWidget);
    expect(find.text('16. Hafta'), findsNWidgets(2));
    expect(find.text('G'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(find.text('Önceki maçlar'), findsNothing);
  });

  testWidgets('"Önceki maçlar" daha fazla hafta ister', (tester) async {
    final repository = _FakeMatchRepository(
      (count) => MatchResults(
        matches: [_match('Erzurumspor', 'Kasımpaşa', 0, 1)],
        hasMore: count < 16,
        isComplete: true,
      ),
    );
    await pump(tester, repository);

    await tester.tap(find.text('Önceki maçlar'));
    await tester.pump();
    await tester.pump();

    expect(repository.requested, [8, 16]);
    expect(find.text('Önceki maçlar'), findsNothing);
  });

  testWidgets('eksik hafta varsa tekrar denenebilir', (tester) async {
    final repository = _FakeMatchRepository(
      (_) => MatchResults(
        matches: [_match('Erzurumspor', 'Kasımpaşa', 0, 1)],
        hasMore: false,
        isComplete: false,
      ),
    );
    await pump(tester, repository);

    expect(find.text('Bazı haftalar yüklenemedi.'), findsOneWidget);
    await tester.tap(find.text('Tekrar dene'));
    await tester.pump();
    await tester.pump();
    expect(repository.requested, [8, 8]);
  });
}
