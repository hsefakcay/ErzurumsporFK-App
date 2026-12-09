import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/news_article.dart';
import '../../domain/repositories/repositories.dart';

/// Haberleri Firestore `news` koleksiyonundan okuyan repository.
class FirebaseNewsRepository implements INewsRepository {
  final FirebaseFirestore _firestore;

  FirebaseNewsRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _news => _firestore.collection('news');

  /// Öne çıkan (featured) olmayan haberleri en yeniden eskiye döndürür.
  @override
  Future<List<NewsArticle>> getLatestNews() async {
    try {
      final snapshot = await _news.orderBy('publishedAt', descending: true).get();
      return snapshot.docs.map(_toArticle).where((article) => !article.isFeatured).toList();
    } catch (e) {
      debugPrint('FirebaseNewsRepository (getLatestNews) hata: $e');
      return [];
    }
  }

  /// `isFeatured` işaretli haberi, yoksa en yeni haberi döndürür.
  @override
  Future<NewsArticle?> getFeaturedNews() async {
    try {
      final featured = await _news.where('isFeatured', isEqualTo: true).limit(1).get();
      if (featured.docs.isNotEmpty) return _toArticle(featured.docs.first);

      final latest = await _news.orderBy('publishedAt', descending: true).limit(1).get();
      return latest.docs.isNotEmpty ? _toArticle(latest.docs.first) : null;
    } catch (e) {
      debugPrint('FirebaseNewsRepository (getFeaturedNews) hata: $e');
      return null;
    }
  }

  /// Firestore'a özgü `Timestamp` tipini domain modeline geçmeden `DateTime`'a çevirir.
  NewsArticle _toArticle(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = Map<String, dynamic>.of(doc.data() ?? const {});
    final publishedAt = data['publishedAt'];
    if (publishedAt is Timestamp) data['publishedAt'] = publishedAt.toDate();
    return NewsArticle.fromJson(data, doc.id);
  }
}
