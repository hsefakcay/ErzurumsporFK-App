import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../domain/models/standing.dart';
import '../../domain/repositories/repositories.dart';
import '../offline/offline_http_client.dart';

/// TheSportsDB API üzerinden puan durumunu çeken repository.
/// Hata durumunda exception fırlatır; UI tekrar dene seçeneği gösterir.
class StandingsRepository implements IStandingsRepository {
  final http.Client _client;

  StandingsRepository({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<List<Standing>> getStandings({String? leagueId, String? season}) async {
    final queryParams = <String, String>{
      'l': (leagueId?.isNotEmpty ?? false) ? leagueId! : SportsDbApi.fallbackLeagueId,
      if (season != null && season.isNotEmpty) 's': season,
    };

    final uri = Uri.parse(
      '${SportsDbApi.baseUrl}/lookuptable.php',
    ).replace(queryParameters: queryParams);
    final response = await _client.get(
      uri,
      // Ücretsiz API'nin istek sınırı düşük; tablo maçlar dışında değişmiyor.
      headers: OfflineHttpClient.reuseFor(const Duration(minutes: 10)),
    );

    if (response.statusCode != 200) {
      throw Exception('Puan durumu alınamadı (HTTP ${response.statusCode})');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    final table = data['table'] as List<dynamic>?;
    return table?.map((item) => Standing.fromJson(item as Map<String, dynamic>)).toList() ?? [];
  }
}
