import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../domain/models/league_info.dart';
import '../../domain/models/match.dart';
import '../../domain/models/match_results.dart';
import '../../domain/repositories/repositories.dart';
import '../offline/offline_http_client.dart';
import '../offline/results_archive.dart';

/// TheSportsDB API üzerinden gerçek maç verisi çeken repository.
///
/// Ücretsiz anahtarda `eventsnext` / `eventslast` yalnızca tek maç döndürüyor.
/// Bu yüzden takımın son haftası bulunur, ardından o haftadan itibaren
/// [roundsAhead] hafta `eventsround` ile çekilip takımın maçları ayıklanır.
/// Ücretsiz anahtarın istek sınırına takılmamak için sonuç [cacheDuration] boyunca saklanır.
class MatchRepository implements IMatchRepository {
  final http.Client _client;
  final DateTime Function() _now;
  final ResultsArchive _archive;

  /// Son haftadan sonra kaç hafta ileriye bakılacağı (sıradaki maç + 5 maç için 6).
  static const int roundsAhead = 6;
  static const Duration cacheDuration = Duration(minutes: 10);

  /// İleriki haftaların programı seyrek değişir; bu süre içinde
  /// uygulama yeniden açılınca tekrar istenmez.
  static const Duration programmeMaxAge = Duration(hours: 6);

  Future<_TeamSchedule>? _scheduleFuture;
  DateTime? _scheduleFetchedAt;

  /// Son yüklemede en az bir yanıt diskten geldi mi?
  bool _servedFromDisk = false;

  MatchRepository({http.Client? client, DateTime Function()? now, ResultsArchive? archive})
    : _client = client ?? http.Client(),
      _archive = archive ?? ResultsArchive(),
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

  @override
  Future<MatchResults> getResults({required int roundCount}) async {
    final schedule = await _schedule();
    final leagueInfo = schedule.leagueInfo;
    final lastRound = schedule.currentRound;

    var isComplete = !schedule.isEmpty;
    if (leagueInfo != null && lastRound > 0) {
      final firstRound = math.max(1, lastRound - roundCount + 1);
      final archivedRounds = {
        for (final event in await _archive.all())
          if (_isInLeague(event, leagueInfo)) int.tryParse('${event['intRound']}'),
      };
      final missing = [
        for (var round = firstRound; round < lastRound; round++)
          if (!archivedRounds.contains(round)) round,
      ];
      final lists = await Future.wait([
        for (final round in missing) _fetchRound(leagueInfo, round),
      ]);
      isComplete = lists.every((list) => list.isNotEmpty);
      await _archiveFinished(lists.expand((list) => list));
    }

    return _resultsFrom(await _archive.all(), leagueInfo, lastRound - roundCount + 1, isComplete);
  }

  /// Arşivdeki maçlardan [firstRound] ve sonrasını, araya giren kupa maçlarıyla döndürür.
  static MatchResults _resultsFrom(
    List<Map<String, dynamic>> events,
    LeagueInfo? leagueInfo,
    int firstRound,
    bool isComplete,
  ) {
    final season = leagueInfo?.season;
    final all =
        events
            .where((event) => season == null || event['strSeason'] == season)
            .map(Match.fromSportsDbJson)
            .toList()
          ..sort((a, b) => b.matchDate.compareTo(a.matchDate));
    if (firstRound <= 1) {
      return MatchResults(matches: all, hasMore: false, isComplete: isComplete);
    }

    final oldest = all
        .where((match) => !match.isCup && match.week >= firstRound)
        .map((match) => match.matchDate)
        .fold<DateTime?>(null, (a, b) => a == null || b.isBefore(a) ? b : a);
    return MatchResults(
      matches: all
          .where(
            (match) => match.isCup
                ? oldest == null || !match.matchDate.isBefore(oldest)
                : match.week >= firstRound,
          )
          .toList(),
      hasMore: true,
      isComplete: isComplete,
    );
  }

  static bool _isInLeague(Map<String, dynamic> event, LeagueInfo info) =>
      event['idLeague'] == info.leagueId && event['strSeason'] == info.season;

  Future<List<Map<String, dynamic>>> _fetchRound(LeagueInfo info, int round, {Duration? maxAge}) =>
      _fetchList(
        'eventsround.php',
        {'id': info.leagueId, 'r': '$round', 's': info.season},
        'events',
        maxAge: maxAge,
      );

  Future<void> _archiveFinished(Iterable<Map<String, dynamic>> events) => _archive.addAll(
    events.where(
      (event) =>
          _involvesTeam(event) &&
          Match.parseStatus(event['strStatus'] as String?) == MatchStatus.finished,
    ),
  );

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
      // Diskten gelen eski veri de tutulmaz; bağlantı gelince yenisi istensin.
      if ((schedule.isEmpty || schedule.isFromDisk) && identical(_scheduleFuture, future)) {
        _scheduleFuture = null;
      }
    });
    return future;
  }

  Future<_TeamSchedule> _loadSchedule() async {
    _servedFromDisk = false;
    final teamLists = await Future.wait([
      _fetchList('eventsnext.php', {'id': SportsDbApi.teamId}, 'events'),
      _fetchList('eventslast.php', {'id': SportsDbApi.teamId}, 'results'),
    ]);
    final teamEvents = [...teamLists[0], ...teamLists[1]];

    await _archiveFinished(teamEvents);

    // Sıradaki veya son maç kupada olabilir; lig bilgisi lig maçından alınır.
    // İkisi de kupadaysa arşivdeki en yeni lig maçına bakılır.
    final leagueEvents = [
      ...teamEvents,
      ...(await _archive.all())..sort((a, b) => '${b['dateEvent']}'.compareTo('${a['dateEvent']}')),
    ].where((event) => !LeagueInfo.isCup('${event['strLeague']}'));
    final leagueInfo = leagueEvents.map(LeagueInfo.fromSportsDbJson).nonNulls.firstOrNull;
    if (leagueInfo == null) {
      return _TeamSchedule.fromEvents(teamEvents, null, 0, isFromDisk: _servedFromDisk);
    }

    // Takımın lig maçlarındaki en son hafta (kupa maçları farklı ligde olabilir).
    final baseRound = leagueEvents
        .where((event) => _isInLeague(event, leagueInfo))
        .map((e) => int.tryParse('${e['intRound']}') ?? 0)
        .fold(0, (a, b) => a > b ? a : b);

    // Bu haftanın maçı zaten yukarıda geldi. Hafta ayrıca yalnızca maç başlamış
    // olabilecekse (güncel skor için) veya maç bilinmiyorsa istenir.
    final baseEvent = teamEvents
        .where((event) => _isInLeague(event, leagueInfo) && '${event['intRound']}' == '$baseRound')
        .map(Match.fromSportsDbJson)
        .firstOrNull;
    final needsBaseRound =
        baseEvent == null ||
        (baseEvent.status != MatchStatus.finished &&
            baseEvent.matchDate.isBefore(_now().add(const Duration(hours: 12))));

    final roundLists = baseRound == 0
        ? const <List<Map<String, dynamic>>>[]
        : await Future.wait([
            if (needsBaseRound) _fetchRound(leagueInfo, baseRound),
            for (var round = baseRound + 1; round <= baseRound + roundsAhead; round++)
              _fetchRound(leagueInfo, round, maxAge: programmeMaxAge),
          ]);

    final roundEvents = roundLists.expand((list) => list).where(_involvesTeam).toList();
    await _archiveFinished(roundEvents);
    return _TeamSchedule.fromEvents(
      [...teamEvents, ...roundEvents],
      leagueInfo,
      baseRound,
      isFromDisk: _servedFromDisk,
    );
  }

  static bool _involvesTeam(Map<String, dynamic> event) =>
      event['idHomeTeam'] == SportsDbApi.teamId || event['idAwayTeam'] == SportsDbApi.teamId;

  /// API'den liste çeker. Hata veya istek sınırında boş liste döner.
  Future<List<Map<String, dynamic>>> _fetchList(
    String endpoint,
    Map<String, String> query,
    String listKey, {
    Duration? maxAge,
  }) async {
    try {
      final uri = Uri.parse('${SportsDbApi.baseUrl}/$endpoint').replace(queryParameters: query);
      final response = await _client.get(
        uri,
        headers: maxAge == null ? null : OfflineHttpClient.reuseFor(maxAge),
      );
      if (response.statusCode != 200) return [];
      if (OfflineHttpClient.isFromDisk(response)) _servedFromDisk = true;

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

  /// Takımın bilinen en son lig haftası; bilinmiyorsa 0.
  final int currentRound;
  final bool isFromDisk;

  const _TeamSchedule({
    required this.upcoming,
    required this.finished,
    required this.leagueInfo,
    required this.currentRound,
    required this.isFromDisk,
  });

  factory _TeamSchedule.fromEvents(
    List<Map<String, dynamic>> events,
    LeagueInfo? leagueInfo,
    int currentRound, {
    required bool isFromDisk,
  }) {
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
      currentRound: currentRound,
      isFromDisk: isFromDisk,
    );
  }

  bool get isEmpty => upcoming.isEmpty && finished.isEmpty;
}
