import 'match.dart';

/// Oynanmış maçlar, en yeniden eskiye.
class MatchResults {
  final List<Match> matches;

  /// Daha eski haftalar var mı?
  final bool hasMore;

  /// Bazı haftalar alınamadıysa `false`; ekran "Tekrar dene" gösterir.
  final bool isComplete;

  const MatchResults({required this.matches, required this.hasMore, required this.isComplete});
}
