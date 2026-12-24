import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../domain/models/news_article.dart';
import '../../domain/models/news_page.dart';
import '../../domain/repositories/repositories.dart';
import '../offline/offline_http_client.dart';

/// Haberleri kulüp sitesinin WordPress REST API'sinden okuyan repository.
///
/// En yeni yazı "öne çıkan" haber olur, kalanlar listede gösterilir. Ana sayfa iki metodu
/// birlikte çağırdığı için yanıt kısa süre önbellekte tutulur ve tek istek atılır.
class WordPressNewsRepository implements INewsRepository {
  static const Duration cacheDuration = Duration(minutes: 10);

  final http.Client _client;
  final DateTime Function() _now;

  Future<List<NewsArticle>>? _cached;
  DateTime? _cachedAt;

  WordPressNewsRepository({http.Client? client, DateTime Function()? now})
    : _client = client ?? http.Client(),
      _now = now ?? DateTime.now;

  @override
  Future<NewsArticle?> getFeaturedNews() async {
    final articles = await _articles();
    return articles.isEmpty ? null : articles.first;
  }

  @override
  Future<List<NewsArticle>> getLatestNews() async {
    final articles = await _articles();
    return articles.skip(1).toList();
  }

  @override
  Future<NewsPage> getNewsPage({int page = 1, String? category}) async {
    final query = {
      'per_page': '${ClubSiteApi.newsPageSize}',
      'page': '$page',
      ..._embedFields,
      if (category != null) 'categories': _categoryIds(category),
    };
    final response = await _client.get(
      Uri.parse(ClubSiteApi.postsUrl).replace(queryParameters: query),
    );

    // Son sayfadan sonrası istenirse WordPress 400 (rest_post_invalid_page_number) döner.
    if (response.statusCode == 400 && page > 1) return NewsPage.empty;
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Haberler alınamadı (HTTP ${response.statusCode})',
        response.request?.url,
      );
    }

    final totalPages = int.tryParse(response.headers['x-wp-totalpages'] ?? '') ?? page;
    return NewsPage(articles: _parse(response), hasMore: page < totalPages);
  }

  static String _categoryIds(String category) {
    final ids = ClubSiteApi.newsCategoryIds[category];
    if (ids == null) throw ArgumentError.value(category, 'category', 'Bilinmeyen haber kategorisi');
    return ids.join(',');
  }

  static const _embedFields = {
    '_embed': 'wp:term,wp:featuredmedia',
    '_fields': 'id,date_gmt,title,content,link,_links,_embedded',
  };

  static List<NewsArticle> _parse(http.Response response) {
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! List) return [];
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(NewsArticle.fromWordPressJson)
        .where((article) => article.title.isNotEmpty)
        .toList();
  }

  Future<List<NewsArticle>> _articles() {
    final cachedAt = _cachedAt;
    final cached = _cached;
    if (cached != null && cachedAt != null && _now().difference(cachedAt) < cacheDuration) {
      return cached;
    }
    _cachedAt = _now();
    return _cached = _fetch().then((articles) {
      // Boş sonuç (ağ hatası olabilir) önbellekte tutulmaz; sonraki açılışta tekrar denenir.
      if (articles.isEmpty) _cached = null;
      return articles;
    });
  }

  Future<List<NewsArticle>> _fetch() async {
    final uri = Uri.parse(
      ClubSiteApi.postsUrl,
    ).replace(queryParameters: {'per_page': '${ClubSiteApi.newsCount}', ..._embedFields});
    try {
      final response = await _client.get(uri);
      if (response.statusCode != 200) {
        debugPrint('WordPressNewsRepository HTTP ${response.statusCode}');
        return [];
      }
      // Diskten gelen eski haberleri bellekte tutma; bağlantı gelince yenisi istensin.
      if (OfflineHttpClient.isFromDisk(response)) _cachedAt = null;
      return _parse(response);
    } catch (e) {
      debugPrint('WordPressNewsRepository hata: $e');
      return [];
    }
  }
}
