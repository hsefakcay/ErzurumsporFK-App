import 'news_article.dart';

/// Haber listesinin bir sayfası. [hasMore] sonraki sayfanın olup olmadığını söyler.
class NewsPage {
  final List<NewsArticle> articles;
  final bool hasMore;

  const NewsPage({required this.articles, required this.hasMore});

  static const empty = NewsPage(articles: [], hasMore: false);
}
