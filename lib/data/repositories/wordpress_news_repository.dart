import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../domain/models/news_article.dart';
import '../../domain/repositories/repositories.dart';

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
    final uri = Uri.parse(ClubSiteApi.postsUrl).replace(
      queryParameters: {
        'per_page': '${ClubSiteApi.newsCount}',
        '_embed': 'wp:term,wp:featuredmedia',
        '_fields': 'id,date_gmt,title,content,link,_links,_embedded',
      },
    );
    try {
      final response = await _client.get(uri);
      if (response.statusCode != 200) {
        debugPrint('WordPressNewsRepository HTTP ${response.statusCode}');
        return [];
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(NewsArticle.fromWordPressJson)
          .where((article) => article.title.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('WordPressNewsRepository hata: $e');
      return [];
    }
  }
}
