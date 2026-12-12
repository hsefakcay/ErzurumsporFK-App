import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../domain/models/board_member.dart';
import '../../domain/models/facility.dart';
import '../../domain/repositories/repositories.dart';

/// Yönetim kurulu ve tesisleri kulüp sitesinin WordPress sayfalarından okur.
///
/// Bu sayfalar nadiren değiştiği için başarılı sonuç uygulama açık kaldığı sürece
/// önbellekte tutulur. Hata durumunda boş liste döner ve sonraki çağrıda tekrar denenir.
class WordPressClubRepository implements IClubRepository {
  final http.Client _client;
  final Map<String, Future<String?>> _pages = {};

  WordPressClubRepository({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<List<BoardMember>> getBoardMembers() async {
    final html = await _page(ClubSiteApi.boardPageSlug);
    return html == null ? [] : BoardMember.listFromWordPressHtml(html);
  }

  @override
  Future<List<Facility>> getFacilities() async {
    const pages = [
      (ClubSiteApi.clubFacilitiesPageSlug, 'Kulüp Tesisleri'),
      (ClubSiteApi.campCenterPageSlug, 'Yüksek İrtifa Kamp Merkezi'),
    ];
    final htmls = await Future.wait(pages.map((page) => _page(page.$1)));
    return [
      for (var i = 0; i < pages.length; i++)
        if (htmls[i] case final html?) Facility.fromWordPressHtml(html, title: pages[i].$2),
    ].where((facility) => !facility.isEmpty).toList();
  }

  /// Sayfanın HTML içeriği; alınamazsa `null` (önbelleğe alınmaz).
  Future<String?> _page(String slug) {
    return _pages[slug] ??= _fetchPage(slug).then((html) {
      if (html == null) _pages.remove(slug);
      return html;
    });
  }

  Future<String?> _fetchPage(String slug) async {
    final uri = Uri.parse(
      ClubSiteApi.pagesUrl,
    ).replace(queryParameters: {'slug': slug, '_fields': 'content'});
    try {
      final response = await _client.get(uri);
      if (response.statusCode != 200) {
        debugPrint('WordPressClubRepository ($slug) HTTP ${response.statusCode}');
        return null;
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! List || decoded.isEmpty) return null;
      final content = (decoded.first as Map<String, dynamic>)['content'];
      return content is Map<String, dynamic> ? content['rendered'] as String? : null;
    } catch (e) {
      debugPrint('WordPressClubRepository ($slug) hata: $e');
      return null;
    }
  }
}
