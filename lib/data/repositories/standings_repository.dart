import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/models/standing.dart';
import '../../domain/repositories/repositories.dart';

/// TheSportsDB API üzerinden gerçek puan durumu verisini çeken repository.
/// DIP: IStandingsRepository arayüzünü implemente eder.
/// leagueId ve season parametreleri ile dinamik lig/sezon desteği sunar.
class StandingsRepository implements IStandingsRepository {
  static const String _baseUrl =
      'https://www.thesportsdb.com/api/v1/json/123/lookuptable.php';

  /// Varsayılan lig ID (Süper Lig) - dinamik parametre gelmezse kullanılır.
  static const String _defaultLeagueId = '4339';

  final http.Client _client;

  StandingsRepository({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<List<Standing>> getStandings({String? leagueId, String? season}) async {
    final effectiveLeagueId = leagueId?.isNotEmpty == true ? leagueId! : _defaultLeagueId;

    // Sezon parametresi varsa URL'e ekle
    final queryParams = <String, String>{'l': effectiveLeagueId};
    if (season != null && season.isNotEmpty) {
      queryParams['s'] = season;
    }

    try {
      final uri = Uri.parse(_baseUrl).replace(queryParameters: queryParams);
      final response = await _client.get(uri);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final tableList = data['table'] as List<dynamic>?;

        if (tableList == null || tableList.isEmpty) {
          return [];
        }

        return tableList
            .map((item) => Standing.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('API yanıt kodu: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
