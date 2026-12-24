import 'package:erzurumsporfk/domain/models/league_info.dart';
import 'package:erzurumsporfk/domain/models/match.dart';
import 'package:erzurumsporfk/domain/models/match_results.dart';
import 'package:erzurumsporfk/domain/models/news_article.dart';
import 'package:erzurumsporfk/domain/repositories/repositories.dart';
import 'package:erzurumsporfk/presentation/pages/home/home_page.dart';
import 'package:erzurumsporfk/presentation/pages/home/widgets/featured_banner.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _FakeMatchRepository implements IMatchRepository {
  final Match match;
  _FakeMatchRepository(this.match);

  @override
  Future<List<Match>> getUpcomingMatches() async => [match];
  @override
  Future<List<Match>> getLastMatches() async => [];
  @override
  Future<Match?> getNextMatch() async => match;
  @override
  Future<MatchResults> getResults({required int roundCount}) async =>
      const MatchResults(matches: [], hasMore: false, isComplete: true);
  @override
  Future<LeagueInfo?> getLeagueInfo() async => null;
}

class _FakeNewsRepository implements INewsRepository {
  @override
  Future<NewsArticle?> getFeaturedNews() async => const NewsArticle(
    id: '1',
    title: 'Öne çıkan haber',
    category: 'Kulüp',
    imageUrl: '',
    timeAgo: 'Bugün',
    publishedAt: null,
  );
  @override
  Future<List<NewsArticle>> getLatestNews() async => [];
  // Sayfanın kullanmadığı metotlar (ör. getNewsPage) için.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('sıradaki maç öne çıkan haberin üstünde gösterilir', (tester) async {
    final match = Match(
      id: 'm1',
      homeTeam: 'Erzurumspor FK',
      homeTeamShort: 'ERZ',
      awayTeam: 'Rakip',
      awayTeamShort: 'RAK',
      matchDate: DateTime.now().add(const Duration(days: 3)),
      stadium: 'Kazım Karabekir Stadyumu',
      league: 'Süper Lig',
      week: 16,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomePage(
            newsRepository: _FakeNewsRepository(),
            matchRepository: _FakeMatchRepository(match),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    final matchTop = tester.getTopLeft(find.text('Sıradaki Maç')).dy;
    final featuredTop = tester.getTopLeft(find.byType(FeaturedBanner)).dy;
    expect(matchTop, lessThan(featuredTop));
  });
}
