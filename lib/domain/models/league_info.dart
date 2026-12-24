/// Lig ve sezon bilgisini taşır.
class LeagueInfo {
  final String leagueId;
  final String leagueName;
  final String season;

  const LeagueInfo({required this.leagueId, required this.leagueName, required this.season});

  /// TheSportsDB etkinlik JSON'ından lig/sezon bilgisini çıkarır.
  /// Alanlardan biri eksikse `null` döner.
  static LeagueInfo? fromSportsDbJson(Map<String, dynamic> json) {
    final leagueId = json['idLeague'] as String? ?? '';
    final leagueName = json['strLeague'] as String? ?? '';
    final season = json['strSeason'] as String? ?? '';
    if (leagueId.isEmpty || leagueName.isEmpty || season.isEmpty) return null;
    return LeagueInfo(leagueId: leagueId, leagueName: leagueName, season: season);
  }

  /// Lig adını Türkçe formatta döndürür.
  /// TheSportsDB'den gelen "Turkish Super Lig" → "Trendyol Süper Lig" gibi.
  static String formatLeagueName(String leagueName) {
    if (isCup(leagueName)) return 'Türkiye Kupası';
    final lower = leagueName.toLowerCase();
    if (lower.contains('super') || lower.contains('süper')) return 'Trendyol Süper Lig';
    if (lower.contains('first') || lower.contains('1.') || lower.contains('1. lig')) {
      return 'Trendyol 1. Lig';
    }
    if (lower.contains('second') || lower.contains('2.') || lower.contains('2. lig')) {
      return 'TFF 2. Lig';
    }
    if (lower.contains('third') || lower.contains('3.') || lower.contains('3. lig')) {
      return 'TFF 3. Lig';
    }
    return leagueName;
  }

  /// Lig değil kupa mı? (TheSportsDB: "Turkish Cup")
  static bool isCup(String leagueName) => leagueName.toLowerCase().contains('cup');

  /// Formatlanmış lig adı.
  String get displayName => formatLeagueName(leagueName);

  /// Sezon bilgisini görüntülenebilir formata çevirir.
  /// "2026-2027" → "2026/2027"
  String get displaySeason => season.replaceAll('-', '/');

  /// Başlık metni: "2026/2027 Süper Lig"
  String get headerLabel => '$displaySeason $displayName';
}
