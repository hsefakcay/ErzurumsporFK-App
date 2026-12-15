import '../../core/utils/date_formatter.dart';
import '../../core/utils/html_text.dart';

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

  /// Haberin kaynak sitedeki adresi (ör. kulüp sitesi). Galeri haberlerinde
  /// fotoğraflar yalnızca orada görülebildiği için detay sayfasında link olarak sunulur.
  final String? sourceUrl;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.imageUrl,
    this.content = '',
    required this.timeAgo,
    required this.publishedAt,
    this.isFeatured = false,
    this.sourceUrl,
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

  /// Kulüp sitesinin WordPress REST API'sindeki bir yazıdan model oluşturur.
  /// `_embed=wp:term,wp:featuredmedia` ile istenmiş yanıt beklenir.
  factory NewsArticle.fromWordPressJson(Map<String, dynamic> json) {
    final embedded = json['_embedded'] as Map<String, dynamic>? ?? const {};
    final dateGmt = json['date_gmt'] as String?;
    final publishedAt = dateGmt != null ? DateTime.tryParse('${dateGmt}Z')?.toLocal() : null;

    return NewsArticle(
      id: '${json['id']}',
      title: HtmlText.decodeEntities(_rendered(json['title'])).trim(),
      category: wordPressCategory(_termNames(embedded['wp:term'])),
      imageUrl: _featuredImage(embedded['wp:featuredmedia']),
      content: HtmlText.toPlainText(_rendered(json['content'])),
      timeAgo: publishedAt != null ? DateFormatter.longDate(publishedAt) : '',
      publishedAt: publishedAt,
      sourceUrl: json['link'] as String?,
    );
  }

  /// "Tüm Haberler" sayfasındaki filtre sırası.
  static const List<String> categories = [
    'Kulüp',
    'Maç',
    'Transfer',
    'Antrenman',
    'Sağlık Raporu',
    'Basın Açıklamaları',
    'Taraftar',
  ];

  /// Uygulamada gösterilen kategoriler, öncelik sırasıyla. Sitedeki bir yazı birden çok
  /// kategoride olabiliyor (ör. hem "Kulüp haberleri" hem "Transfer Haberleri");
  /// en belirleyici olanı seçilir.
  static const List<(String, String)> _categoryPriority = [
    ('transfer', 'Transfer'),
    ('sağlık', 'Sağlık Raporu'),
    ('maç', 'Maç'),
    ('antrenman', 'Antrenman'),
    ('taraftar', 'Taraftar'),
    ('basın', 'Basın Açıklamaları'),
  ];

  /// Sitedeki kategori adlarını uygulamanın kategorilerine indirger; eşleşme yoksa "Kulüp".
  static String wordPressCategory(List<String> siteCategories) {
    final lower = siteCategories.map((c) => c.toLowerCase()).toList();
    for (final (keyword, label) in _categoryPriority) {
      if (lower.any((c) => c.contains(keyword))) return label;
    }
    return 'Kulüp';
  }

  static String _rendered(Object? field) =>
      field is Map<String, dynamic> ? field['rendered'] as String? ?? '' : '';

  /// `wp:term` listelerinin ilki kategorilerdir (ikincisi etiketler).
  static List<String> _termNames(Object? terms) {
    if (terms is! List || terms.isEmpty || terms.first is! List) return const [];
    return (terms.first as List)
        .whereType<Map<String, dynamic>>()
        .map((term) => HtmlText.decodeEntities(term['name'] as String? ?? ''))
        .toList();
  }

  /// Mobilde tam boy (2560px) görsel yerine `large` (~1024px) boyutu tercih edilir.
  static String _featuredImage(Object? media) {
    if (media is! List || media.isEmpty || media.first is! Map<String, dynamic>) return '';
    final first = media.first as Map<String, dynamic>;
    final sizes = (first['media_details'] as Map<String, dynamic>?)?['sizes'];
    if (sizes is Map<String, dynamic>) {
      for (final size in const ['large', 'medium_large']) {
        final url = (sizes[size] as Map<String, dynamic>?)?['source_url'] as String?;
        if (url != null && url.isNotEmpty) return url;
      }
    }
    return first['source_url'] as String? ?? '';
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
