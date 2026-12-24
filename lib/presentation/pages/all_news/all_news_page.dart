import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/models/news_article.dart';
import '../../../domain/repositories/repositories.dart';
import '../../widgets/news_card.dart';
import '../../widgets/state_views.dart';
import '../news_detail/news_detail_page.dart';
import 'widgets/news_category_bar.dart';

/// Tüm haberler: kategori filtresi, aşağı kaydırdıkça yeni sayfa, aşağı çekerek yenileme.
class AllNewsPage extends StatefulWidget {
  final INewsRepository newsRepository;

  const AllNewsPage({super.key, required this.newsRepository});

  @override
  State<AllNewsPage> createState() => _AllNewsPageState();
}

class _AllNewsPageState extends State<AllNewsPage> {
  /// Listenin sonuna bu kadar kala sonraki sayfa istenir.
  static const double _loadMoreThreshold = 600;

  final _scrollController = ScrollController();
  final List<NewsArticle> _articles = [];

  String? _category;
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  Object? _error;

  /// Her filtre değişikliğinde artar; eski isteklerin geç gelen yanıtları yok sayılır.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadMore();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Hata sonrası kaydırmak isteği tekrarlamaz; kullanıcı "Tekrar dene"ye basar.
    if (_error != null) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    final generation = _generation;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await widget.newsRepository.getNewsPage(page: _page + 1, category: _category);
      if (!mounted || generation != _generation) return;
      setState(() {
        _page++;
        _articles.addAll(result.articles);
        _hasMore = result.hasMore;
      });
    } catch (e) {
      if (!mounted || generation != _generation) return;
      setState(() => _error = e);
    } finally {
      if (mounted && generation == _generation) setState(() => _loading = false);
    }
  }

  /// Listeyi sıfırlayıp ilk sayfadan yükler (filtre değişimi, yenileme).
  Future<void> _reset({String? category}) {
    setState(() {
      _generation++;
      _category = category;
      _articles.clear();
      _page = 0;
      _hasMore = true;
      _loading = false;
      _error = null;
    });
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
    return _loadMore();
  }

  void _openArticle(NewsArticle article, String heroTag) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NewsDetailPage(article: article, heroTag: heroTag),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Haberler', style: AppTextStyles.headlineMd), centerTitle: true),
      body: Column(
        children: [
          const SizedBox(height: AppSpacing.sm),
          NewsCategoryBar(
            selected: _category,
            onSelected: (category) {
              if (category != _category) _reset(category: category);
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_articles.isEmpty) {
      if (_error != null) {
        return MessageView(
          icon: Icons.wifi_off_rounded,
          message: 'Haberler yüklenemedi. İnternet bağlantını kontrol et.',
          onRetry: _loadMore,
        );
      }
      if (_loading || _hasMore) return const LoadingView();
      return MessageView(
        icon: Icons.article_outlined,
        message: _category == null ? 'Henüz haber yok.' : '"$_category" kategorisinde haber yok.',
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => _reset(category: _category),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.lg,
        ),
        itemCount: _articles.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (_, index) {
          if (index == _articles.length) return _buildFooter();
          final article = _articles[index];
          final heroTag = 'all-news-${article.id}';
          return NewsCard(
            article: article,
            heroTag: heroTag,
            onTap: () => _openArticle(article, heroTag),
          );
        },
      ),
    );
  }

  /// Liste sonu: yükleniyor, hata (tekrar dene) veya hiçbir şey.
  Widget _buildFooter() {
    if (_error != null) {
      return Center(
        child: TextButton.icon(
          onPressed: _loadMore,
          icon: const Icon(Icons.refresh),
          label: const Text('Daha fazla yüklenemedi. Tekrar dene'),
        ),
      );
    }
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.md),
        child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }
    return const SizedBox.shrink();
  }
}
