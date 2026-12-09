/// Haber modeli
class NewsArticle {
  final String id;
  final String title;
  final String category;
  final String imageUrl;
  final String? content;
  final String timeAgo;
  final DateTime? publishedAt;
  final bool isFeatured;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    this.content = '',
    required this.timeAgo,
    required this.publishedAt,
    this.isFeatured = false,
  });

  /// JSON'dan model oluşturur.
  /// `publishedAt`: `DateTime`, epoch milisaniye (`int`) veya ISO-8601 `String` olabilir.
  factory NewsArticle.fromJson(Map<String, dynamic> json, String id) {
    return NewsArticle(
      id: id,
      title: json['title'] as String? ?? 'Başlıksız Haber',
      category: json['category'] as String? ?? 'Genel',
      imageUrl: json['imageUrl'] as String? ?? '',
      content: json['content'] as String? ?? '',
      timeAgo: json['timeAgo'] as String? ?? '',
      publishedAt: _parseDate(json['publishedAt']),
      isFeatured: json['isFeatured'] == true,
    );
  }

  static DateTime? _parseDate(Object? value) {
    return switch (value) {
      DateTime() => value,
      int() => DateTime.fromMillisecondsSinceEpoch(value),
      String() => DateTime.tryParse(value),
      _ => null,
    };
  }
}
