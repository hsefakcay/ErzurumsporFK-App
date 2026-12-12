import 'match.dart';

/// Ana sayfada öne çıkarılacak maçı seçer.
///
/// Kural: Bugün (yerel saatle) biten bir maç varsa gün boyunca skoruyla o gösterilir;
/// ertesi gün sıradaki maça geçilir. Bugün biten maç yoksa sıradaki (canlı dahil) maç döner.
abstract final class MatchSpotlight {
  static Match? select({
    required List<Match> finished,
    required List<Match> upcoming,
    required DateTime now,
  }) {
    for (final match in finished) {
      if (match.isOnSameDayAs(now)) return match;
    }
    return upcoming.isNotEmpty ? upcoming.first : null;
  }
}
