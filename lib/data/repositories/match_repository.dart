import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../domain/models/league_info.dart';
import '../../domain/models/match.dart';
import '../../domain/repositories/repositories.dart';

/// TheSportsDB API üzerinden gerçek maç verisi çeken repository.
class MatchRepository implements IMatchRepository {
  final http.Client _client;

  MatchRepository({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<List<Match>> getUpcomingMatches() async {
    final events = await _fetchEvents('eventsnext.php', 'events');
    return events.map(Match.fromSportsDbJson).toList();
  }

  @override
  Future<Match?> getNextMatch() async {
    final matches = await getUpcomingMatches();
    return matches.isNotEmpty ? matches.first : null;
  }

  @override
  Future<List<Match>> getLastMatches() async {
    final results = await _fetchEvents('eventslast.php', 'results');
    return results.map(Match.fromSportsDbJson).toList();
  }

  /// Lig/sezon bilgisini önce gelecek maçlardan, yoksa son maçlardan çıkarır.
  @override
  Future<LeagueInfo?> getLeagueInfo() async {
    final upcoming = await _fetchEvents('eventsnext.php', 'events');
    if (upcoming.isNotEmpty) return LeagueInfo.fromSportsDbJson(upcoming.first);

    final last = await _fetchEvents('eventslast.php', 'results');
    if (last.isNotEmpty) return LeagueInfo.fromSportsDbJson(last.last);

    return null;
  }

  /// Takımın etkinlik listesini çeker. Hata durumunda boş liste döner.
  Future<List<Map<String, dynamic>>> _fetchEvents(String endpoint, String listKey) async {
    try {
      final uri = Uri.parse('${SportsDbApi.baseUrl}/$endpoint?id=${SportsDbApi.teamId}');
      final response = await _client.get(uri);
      if (response.statusCode != 200) return [];

      final data = json.decode(response.body) as Map<String, dynamic>;
      final list = data[listKey] as List<dynamic>?;
      return list?.cast<Map<String, dynamic>>() ?? [];
    } catch (e) {
      debugPrint('MatchRepository ($endpoint) hata: $e');
      return [];
    }
  }
}
