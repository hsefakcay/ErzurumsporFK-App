import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'disk_store.dart';

/// Takımın biten maçlarını (ham TheSportsDB kayıtları) saklar.
///
/// Biten maç değişmediği için aynı hafta tekrar istenmez; bu, ücretsiz API'nin
/// istek sınırına (kısa sürede ~10) takılmayı önler. Ücretsiz API eski kupa maçlarını her
/// zaman listelemediğinden, bir kez görülen kupa sonucu da burada kalır.
/// [store] verilmezse kayıtlar yalnızca bellekte tutulur. [seed], uygulamayla gelen
/// başlangıç kaydıdır (`tool/sportsdb/update_results.mjs` üretir).
class ResultsArchive {
  static const _fileName = 'results.json';

  final DiskStore? _store;
  final Future<String> Function()? _seed;
  Future<Map<String, Map<String, dynamic>>>? _loaded;

  ResultsArchive({DiskStore? store, Future<String> Function()? seed})
    : _store = store,
      _seed = seed;

  Future<Map<String, Map<String, dynamic>>> _events() => _loaded ??= _load();

  Future<Map<String, Map<String, dynamic>>> _load() async {
    final saved = await _store?.read(_fileName);
    return {
      if (_seed case final seed?) ...await _decode(seed),
      if (saved != null) ...await _decode(() async => utf8.decode(saved)),
    };
  }

  static Future<Map<String, Map<String, dynamic>>> _decode(Future<String> Function() read) async {
    try {
      final decoded = jsonDecode(await read()) as Map<String, dynamic>;
      return decoded.map((id, event) => MapEntry(id, event as Map<String, dynamic>));
    } catch (e) {
      debugPrint('Sonuç arşivi okunamadı: $e');
      return {};
    }
  }

  Future<List<Map<String, dynamic>>> all() async => (await _events()).values.toList();

  /// Biten maçları ekler; aynı maçın yeni kaydı eskisinin yerine geçer.
  Future<void> addAll(Iterable<Map<String, dynamic>> events) async {
    final archive = await _events();
    var changed = false;
    for (final event in events) {
      final id = event['idEvent'] as String?;
      if (id == null || mapEquals(archive[id], event)) continue;
      archive[id] = event;
      changed = true;
    }
    if (changed) await _store?.write(_fileName, utf8.encode(jsonEncode(archive)));
  }
}
