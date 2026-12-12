import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../domain/models/league_info.dart';
import '../../domain/models/match.dart';
import '../../domain/repositories/repositories.dart';

/// TheSportsDB API üzerinden gerçek maç verisi çeken repository.
///
/// Ücretsiz anahtarda `eventsnext` / `eventslast` yalnızca tek maç döndürüyor.
/// Bu yüzden takımın son haftası bulunur, ardından o haftadan itibaren
/// [roundsAhead] hafta `eventsround` ile çekilip takımın maçları ayıklanır.
/// Ücretsiz anahtarın istek sınırına takılmamak için sonuç [cacheDuration] boyunca saklanır.
class MatchRepository implements IMatchRepository {
  final http.Client _client;
  final DateTime Function() _now;

  /// Son haftadan sonra kaç hafta ileriye bakılacağı (sıradaki maç + 5 maç için 6).
  static const int roundsAhead = 6;
  static const Duration cacheDuration = Duration(minutes: 10);

  Future<_TeamSchedule>? _scheduleFuture;
  DateTime? _scheduleFetchedAt;

  MatchRepository({http.Client? client, DateTime Function()? now})
    : _client = client ?? http.Client(),
      _now = now ?? DateTime.now;

  /// Oynanmamış (canlı dahil) maçlar, tarihe göre artan sırada.
  @override
  Future<List<Match>> getUpcomingMatches() async => (await _schedule()).upcoming;

  @override
  Future<Match?> getNextMatch() async {
    final upcoming = await getUpcomingMatches();
    return upcoming.isNotEmpty ? upcoming.first : null;
  }

  /// Bitmiş maçlar, en yeniden eskiye.
  @override
  Future<List<Match>> getLastMatches() async => (await _schedule()).finished;

  @override
  Future<LeagueInfo?> getLeagueInfo() async => (await _schedule()).leagueInfo;

  /// Takım programını önbellekten verir; süresi dolmuşsa yeniden çeker.
  /// Hata durumunda önbelleğe alınmaz, sonraki çağrı tekrar dener.
  Future<_TeamSchedule> _schedule() {
    final fetchedAt = _scheduleFetchedAt;
    final cached = _scheduleFuture;
    if (cached != null && fetchedAt != null && _now().difference(fetchedAt) < cacheDuration) {
      return cached;
    }
    _scheduleFetchedAt = _now();
    final future = _loadSchedule();
    _scheduleFuture = future;
    future.then((schedule) {
      // Hiç veri gelmediyse (ör. istek sınırı) önbellekte tutma.
      if (schedule.isEmpty && identical(_scheduleFuture, future)) _scheduleFuture = null;
    });
    return future;
  }

  Future<_TeamSchedule> _loadSchedule() async {
    final teamLists = await Future.wait([
      _fetchList('eventsnext.php', {'id': SportsDbApi.teamId}, 'events'),
      _fetchList('eventslast.php', {'id': SportsDbApi.teamId}, 'results'),
    ]);
    final teamEvents = [...teamLists[0], ...teamLists[1]];

    final leagueInfo = teamEvents.map(LeagueInfo.fromSportsDbJson).nonNulls.firstOrNull;
    if (leagueInfo == null) return _TeamSchedule.fromEvents(teamEvents, null);

    // Takımın lig maçlarındaki en son hafta (kupa maçları farklı ligde olabilir).
    final baseRound = teamEvents
        .where((e) => e['idLeague'] == leagueInfo.leagueId)
        .map((e) => int.tryParse('${e['intRound']}') ?? 0)
        .fold(0, (a, b) => a > b ? a : b);

    final roundLists = baseRound == 0
        ? const <List<Map<String, dynamic>>>[]
        : await Future.wait([
            for (var round = baseRound; round <= baseRound + roundsAhead; round++)
              _fetchList('eventsround.php', {
                'id': leagueInfo.leagueId,
                'r': '$round',
                's': leagueInfo.season,
              }, 'events'),
          ]);

    final roundEvents = roundLists.expand((list) => list).where(_involvesTeam);
    return _TeamSchedule.fromEvents([...teamEvents, ...roundEvents], leagueInfo);
  }

  static bool _involvesTeam(Map<String, dynamic> event) =>
      event['idHomeTeam'] == SportsDbApi.teamId || event['idAwayTeam'] == SportsDbApi.teamId;

  /// API'den liste çeker. Hata veya istek sınırında boş liste döner.
  Future<List<Map<String, dynamic>>> _fetchList(
    String endpoint,
    Map<String, String> query,
    String listKey,
  ) async {
    try {
      final uri = Uri.parse('${SportsDbApi.baseUrl}/$endpoint').replace(queryParameters: query);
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

/// Takımın bilinen maçları; tekrarlar ayıklanmış ve duruma göre ayrılmış.
class _TeamSchedule {
  final List<Match> upcoming;
  final List<Match> finished;
  final LeagueInfo? leagueInfo;

  const _TeamSchedule({required this.upcoming, required this.finished, this.leagueInfo});

  factory _TeamSchedule.fromEvents(List<Map<String, dynamic>> events, LeagueInfo? leagueInfo) {
    // Aynı maç hem eventsnext hem eventsround'dan gelebilir; sonraki kayıt (daha güncel) kazanır.
    final byId = <String, Match>{};
    for (final event in events) {
      final match = Match.fromSportsDbJson(event);
      if (match.id.isNotEmpty) byId[match.id] = match;
    }
    final matches = byId.values.toList();

    return _TeamSchedule(
      upcoming: matches.where((m) => m.status != MatchStatus.finished).toList()
        ..sort((a, b) => a.matchDate.compareTo(b.matchDate)),
      finished: matches.where((m) => m.status == MatchStatus.finished).toList()
        ..sort((a, b) => b.matchDate.compareTo(a.matchDate)),
      leagueInfo: leagueInfo,
    );
  }

  bool get isEmpty => upcoming.isEmpty && finished.isEmpty;
}
