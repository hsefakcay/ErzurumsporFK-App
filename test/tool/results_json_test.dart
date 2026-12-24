import 'dart:convert';
import 'dart:io';

import 'package:erzurumsporfk/domain/models/match.dart';
import 'package:flutter_test/flutter_test.dart';

/// Uygulamayla gelen sonuç dosyasının okunabildiğini ve eksiksiz olduğunu denetler.
void main() {
  test('assets/data/results.json yalnızca Erzurumspor\'un biten maçlarını içerir', () {
    final json =
        jsonDecode(File('assets/data/results.json').readAsStringSync()) as Map<String, dynamic>;
    final matches = json.values.map((e) => Match.fromSportsDbJson(e as Map<String, dynamic>));

    expect(matches, isNotEmpty);
    for (final match in matches) {
      expect(match.outcome, isNotNull, reason: '${match.homeTeam} - ${match.awayTeam}');
      expect('${match.homeTeam} ${match.awayTeam}'.toLowerCase(), contains('erzurum'));
    }

    final rounds = matches.where((m) => !m.isCup).map((m) => m.week).toList()..sort();
    expect(
      rounds,
      List.generate(rounds.length, (i) => i + 1),
      reason: 'Arada eksik hafta olmamalı',
    );
  });
}
