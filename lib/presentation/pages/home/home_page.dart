import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/models/news_article.dart';
import '../../../domain/models/match.dart';
import '../../../domain/models/match_spotlight.dart';
import '../../../domain/repositories/repositories.dart';
import '../all_news/all_news_page.dart';
import '../news_detail/news_detail_page.dart';
import 'widgets/featured_banner.dart';
import 'widgets/home_match_card.dart';
import '../../widgets/news_card.dart';
import 'widgets/section_header.dart';

/// Ana sayfa.
/// SRP: Sadece ana sayfa düzenini (layout) yönetir.
/// Alt widget'lar ayrı dosyalarda tanımlıdır.
class HomePage extends StatefulWidget {
  final INewsRepository newsRepository;
  final IMatchRepository matchRepository;

  const HomePage({super.key, required this.newsRepository, required this.matchRepository});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<NewsArticle?> _featuredFuture;
  late Future<List<NewsArticle>> _newsFuture;
  late Future<Match?> _matchFuture;

  @override
  void initState() {
    super.initState();
    _featuredFuture = widget.newsRepository.getFeaturedNews();
    _newsFuture = widget.newsRepository.getLatestNews();
    _matchFuture = _loadSpotlightMatch();
  }

  /// Bugün biten maç varsa onu, yoksa sıradaki maçı getirir.
  Future<Match?> _loadSpotlightMatch() async {
    final results = await Future.wait([
      widget.matchRepository.getLastMatches(),
      widget.matchRepository.getUpcomingMatches(),
    ]);
    return MatchSpotlight.select(finished: results[0], upcoming: results[1], now: DateTime.now());
  }

  /// Haber detayına geçer. [heroTag] kaynak widget'taki görselle eşleşmelidir.
  void _openArticle(NewsArticle article, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NewsDetailPage(article: article, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sıradaki maç ilk ekranda görünsün diye en üstte; öne çıkan haber altında.
          _buildNextMatchSection(),
          _buildFeaturedSection(),
          const SizedBox(height: AppSpacing.xl),
          _buildNewsHeader(),
          const SizedBox(height: AppSpacing.md),
          _buildNewsList(),
        ],
      ),
    );
  }

  /// Öne çıkan haber banner'ı.
  Widget _buildFeaturedSection() {
    return FutureBuilder<NewsArticle?>(
      future: _featuredFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 300,
            child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
          );
        }
        final featured = snapshot.data;
        if (featured != null) {
          final heroTag = 'featured-${featured.id}';
          return FeaturedBanner(
            article: featured,
            heroTag: heroTag,
            onTap: () => _openArticle(featured, heroTag),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  /// Maç bölümü: bugün biten maçın sonucu, canlı maç veya sıradaki maç.
  Widget _buildNextMatchSection() {
    return FutureBuilder<Match?>(
      future: _matchFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        final match = snapshot.data;
        if (match == null) return const SizedBox.shrink();

        final (icon, title) = switch (match.status) {
          MatchStatus.finished => (Icons.scoreboard_outlined, 'Maç Sonucu'),
          MatchStatus.live => (Icons.sensors, 'Canlı Maç'),
          MatchStatus.upcoming => (Icons.sports_soccer, 'Sıradaki Maç'),
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(icon: icon, title: title),
            const SizedBox(height: AppSpacing.md),
            HomeMatchCard(match: match),
            const SizedBox(height: AppSpacing.xl),
          ],
        );
      },
    );
  }

  /// Son haberler başlığı.
  Widget _buildNewsHeader() {
    return SectionHeader(
      icon: Icons.article_outlined,
      title: 'Son Haberler',
      trailing: TextButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AllNewsPage(newsRepository: widget.newsRepository),
          ),
        ),
        child: Text(
          'Tümünü Gör',
          style: AppTextStyles.labelMd.copyWith(color: AppColors.primary.withValues(alpha: 0.8)),
        ),
      ),
    );
  }

  /// Haber listesi.
  Widget _buildNewsList() {
    return FutureBuilder<List<NewsArticle>>(
      future: _newsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        final news = snapshot.data ?? [];
        if (news.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Text('Henüz haber bulunmuyor.'),
          );
        }
        return Column(
          children: news
              .map(
                (a) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: NewsCard(
                    article: a,
                    heroTag: 'news-${a.id}',
                    onTap: () => _openArticle(a, 'news-${a.id}'),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
