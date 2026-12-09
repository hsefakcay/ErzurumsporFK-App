/// TheSportsDB yanıtlarını taklit eden test verileri.
library;

Map<String, dynamic> sportsDbEvent({
  String idEvent = '1001',
  String homeTeam = 'Erzurumspor',
  String awayTeam = 'Kasımpaşa',
  String? timestamp = '2026-12-13T13:00:00',
  String status = 'Not Started',
  String? homeScore,
  String? awayScore,
  String idLeague = '4339',
  String league = 'Turkish Super Lig',
  String season = '2026-2027',
}) => {
  'idEvent': idEvent,
  'strHomeTeam': homeTeam,
  'strAwayTeam': awayTeam,
  'strTimestamp': timestamp,
  'dateEvent': '2026-12-13',
  'strTime': '13:00:00',
  'strStatus': status,
  'intHomeScore': homeScore,
  'intAwayScore': awayScore,
  'strVenue': 'Kazım Karabekir Stadyumu',
  'intRound': '15',
  'idLeague': idLeague,
  'strLeague': league,
  'strSeason': season,
};
