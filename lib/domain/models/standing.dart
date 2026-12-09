/// Puan durumu modeli - TheSportsDB API yanıtına uygun.
class Standing {
  final String idStanding;
  final int rank;
  final String idTeam;
  final String teamName;
  final String? badgeUrl;
  final String league;
  final String season;
  final String form;
  final String? description;
  final int played;
  final int won;
  final int lost;
  final int drawn;
  final int goalsFor;
  final int goalsAgainst;
  final int goalDifference;
  final int points;

  const Standing({
    required this.idStanding,
    required this.rank,
    required this.idTeam,
    required this.teamName,
    this.badgeUrl,
    required this.league,
    required this.season,
    required this.form,
    this.description,
    required this.played,
    required this.won,
    required this.lost,
    required this.drawn,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.goalDifference,
    required this.points,
  });

  /// JSON'dan model oluşturur.
  factory Standing.fromJson(Map<String, dynamic> json) {
    return Standing(
      idStanding: json['idStanding'] as String? ?? '',
      rank: int.tryParse(json['intRank']?.toString() ?? '') ?? 0,
      idTeam: json['idTeam'] as String? ?? '',
      teamName: json['strTeam'] as String? ?? '',
      badgeUrl: json['strBadge'] as String?,
      league: json['strLeague'] as String? ?? '',
      season: json['strSeason'] as String? ?? '',
      form: json['strForm'] as String? ?? '',
      description: json['strDescription'] as String?,
      played: int.tryParse(json['intPlayed']?.toString() ?? '') ?? 0,
      won: int.tryParse(json['intWin']?.toString() ?? '') ?? 0,
      lost: int.tryParse(json['intLoss']?.toString() ?? '') ?? 0,
      drawn: int.tryParse(json['intDraw']?.toString() ?? '') ?? 0,
      goalsFor: int.tryParse(json['intGoalsFor']?.toString() ?? '') ?? 0,
      goalsAgainst: int.tryParse(json['intGoalsAgainst']?.toString() ?? '') ?? 0,
      goalDifference: int.tryParse(json['intGoalDifference']?.toString() ?? '') ?? 0,
      points: int.tryParse(json['intPoints']?.toString() ?? '') ?? 0,
    );
  }

  /// Erzurumspor mu kontrol eder.
  bool get isErzurumspor => teamName.toLowerCase().contains('erzurum');

  /// API'nin `strDescription` alanından takımın sezon sonu bölgesini çıkarır.
  /// Hem Süper Lig (Avrupa kupaları) hem 1. Lig (çıkma/playoff) açıklamalarını destekler.
  StandingZone get zone {
    final desc = description?.toLowerCase() ?? '';
    if (desc.contains('relegation')) return StandingZone.relegation;
    if (desc.contains('champions league')) return StandingZone.championsLeague;
    if (desc.contains('europa') || desc.contains('conference')) return StandingZone.europe;
    if (desc.contains('promotion playoff')) return StandingZone.promotionPlayoff;
    if (desc.contains('playoff')) return StandingZone.qualificationPlayoff;
    if (desc.contains('promotion')) return StandingZone.promotion;
    return StandingZone.none;
  }
}

/// Puan durumundaki sezon sonu bölgeleri.
enum StandingZone {
  championsLeague,
  europe,
  promotion,
  promotionPlayoff,
  qualificationPlayoff,
  relegation,
  none,
}
