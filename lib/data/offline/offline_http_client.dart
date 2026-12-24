import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'disk_store.dart';

/// Başarılı JSON yanıtlarını diske yazan, ağdan yanıt alınamayınca son kaydı veren istemci.
///
/// Haber, fikstür, puan durumu ve kurumsal sayfalar bunu kullanır; repository'lerin
/// internet olup olmadığını bilmesi gerekmez. Yanıt şu durumlarda diskten verilir:
/// bağlantı yok, zaman aşımı, sunucu hatası (5xx) veya istek sınırı (429).
class OfflineHttpClient extends http.BaseClient {
  static const _fromDiskHeader = 'x-from-disk';
  static const _maxAgeHeader = 'x-disk-max-age';
  static const _savedAtHeader = 'x-saved-at';

  /// Diskteki kayıt [maxAge] süresinden yeniyse ağa hiç gidilmez. Seyrek değişen
  /// verilerde (ör. ileriki haftalar) istek sayısını azaltmak için `get`'e verilir.
  static Map<String, String> reuseFor(Duration maxAge) => {_maxAgeHeader: '${maxAge.inSeconds}'};

  final http.Client _inner;
  final DiskStore _store;

  /// Diskte kayıt varken ağın en fazla bekleneceği süre.
  final Duration timeoutWithCopy;

  /// Diskte kayıt yokken ağın en fazla bekleneceği süre.
  final Duration timeoutWithoutCopy;

  final DateTime Function() _now;
  final ValueNotifier<bool> _isOffline = ValueNotifier(false);

  OfflineHttpClient({
    required DiskStore store,
    http.Client? inner,
    DateTime Function()? now,
    this.timeoutWithCopy = const Duration(seconds: 6),
    this.timeoutWithoutCopy = const Duration(seconds: 20),
  }) : _store = store,
       _now = now ?? DateTime.now,
       _inner = inner ?? http.Client();

  /// Son istekte ağa ulaşılamadıysa `true`; ekranda "çevrimdışı" bilgisi için.
  ValueListenable<bool> get isOffline => _isOffline;

  /// Yanıt diskten mi geldi? Repository'ler böyle bir yanıtı bellekte tutmaz ki
  /// bağlantı gelince güncel veri hemen istensin.
  static bool isFromDisk(http.BaseResponse response) =>
      response.headers.containsKey(_fromDiskHeader);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.method != 'GET') return _inner.send(request);

    final url = request.url.toString();
    final maxAge = int.tryParse(request.headers.remove(_maxAgeHeader) ?? '');
    final copy = await _read(url);
    if (copy != null && maxAge != null) {
      final savedAt = DateTime.tryParse(copy.headers[_savedAtHeader] ?? '');
      final age = savedAt == null ? null : _now().difference(savedAt);
      if (age != null && !age.isNegative && age.inSeconds < maxAge) {
        copy.headers.remove(_fromDiskHeader); // Yeterince yeni; güncel yanıt sayılır.
        return _stream(copy, request);
      }
    }

    try {
      final response = await _inner
          .send(request)
          .then(http.Response.fromStream)
          .timeout(copy == null ? timeoutWithoutCopy : timeoutWithCopy);
      _isOffline.value = false;

      final isServerProblem = response.statusCode == 429 || response.statusCode >= 500;
      if (isServerProblem && copy != null) return _stream(copy, request);
      if (response.statusCode == 200 && _isJson(response.bodyBytes)) {
        // Yazmayı bekletme; ekran diskten bağımsız açılsın.
        unawaited(_write(url, response));
      }
      return _stream(response, request);
    } catch (e) {
      _isOffline.value = true;
      if (copy == null) rethrow;
      debugPrint('Diskteki kayıt kullanıldı: ${request.url.path} ($e)');
      return _stream(copy, request);
    }
  }

  @override
  void close() {
    _inner.close();
    super.close();
  }

  static http.StreamedResponse _stream(http.Response response, http.BaseRequest request) =>
      http.StreamedResponse(
        Stream.value(response.bodyBytes),
        response.statusCode,
        contentLength: response.bodyBytes.length,
        headers: response.headers,
        reasonPhrase: response.reasonPhrase,
        request: request,
      );

  // İlk satır başlıklar (JSON), devamı yanıtın kendisi.
  Future<void> _write(String url, http.Response response) {
    final head = jsonEncode({
      'url': url,
      'headers': {
        _savedAtHeader: _now().toIso8601String(),
        for (final name in const ['content-type', 'x-wp-totalpages'])
          if (response.headers[name] case final value?) name: value,
      },
    });
    return _store.write(_fileName(url), [...utf8.encode('$head\n'), ...response.bodyBytes]);
  }

  Future<http.Response?> _read(String url) async {
    final bytes = await _store.read(_fileName(url));
    if (bytes == null) return null;
    try {
      final lineEnd = bytes.indexOf(0x0A);
      final head = jsonDecode(utf8.decode(bytes.sublist(0, lineEnd))) as Map<String, dynamic>;
      if (head['url'] != url) return null;
      return http.Response.bytes(
        bytes.sublist(lineEnd + 1),
        200,
        headers: {...(head['headers'] as Map).cast<String, String>(), _fromDiskHeader: 'true'},
      );
    } catch (e) {
      debugPrint('Diskteki kayıt okunamadı: $e');
      return null;
    }
  }

  static bool _isJson(Uint8List body) {
    for (final byte in body) {
      if (byte == 0x20 || byte == 0x0A || byte == 0x0D || byte == 0x09) continue;
      return byte == 0x7B || byte == 0x5B; // { veya [
    }
    return false;
  }

  /// URL'den kısa ve sabit dosya adı (FNV-1a). Çakışma olursa [_read] URL'yi karşılaştırır.
  static String _fileName(String url) {
    var hash = 0xcbf29ce484222325;
    for (final byte in utf8.encode(url)) {
      hash = (hash ^ byte) * 0x100000001b3;
    }
    return '${hash.toUnsigned(64).toRadixString(16).replaceFirst('-', 'n')}.cache';
  }
}
