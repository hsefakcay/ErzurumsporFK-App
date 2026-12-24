import 'dart:convert';
import 'dart:io';

import 'package:erzurumsporfk/data/offline/disk_store.dart';
import 'package:erzurumsporfk/data/offline/offline_http_client.dart';
import 'package:erzurumsporfk/data/offline/results_archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory directory;
  late DiskStore store;
  late Future<http.Response> Function() network;

  final url = Uri.parse('https://example.com/haberler?page=1');

  http.Response json(Object body, {int status = 200}) => http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    status,
    headers: {'content-type': 'application/json; charset=utf-8', 'x-wp-totalpages': '7'},
  );

  /// Her çağrıda yeni istemci: uygulamanın kapatılıp açılması gibi.
  OfflineHttpClient open() => OfflineHttpClient(store: store, inner: MockClient((_) => network()));

  /// Yazma arka planda yapıldığı için dosyanın oluşmasını bekler.
  Future<void> waitForWrite() async {
    for (var i = 0; i < 100; i++) {
      if (directory.listSync().any((f) => f.path.endsWith('.cache'))) return;
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('Yanıt diske yazılmadı');
  }

  setUp(() {
    directory = Directory.systemTemp.createTempSync('offline_test');
    store = DiskStore(() async => directory);
  });
  tearDown(() => directory.deleteSync(recursive: true));

  test('internet yokken son kaydı Türkçe karakterleri ve başlıklarıyla verir', () async {
    network = () async => json({'baslik': 'Şampiyon Erzurumspor'});
    await open().get(url);
    await waitForWrite();

    network = () async => throw const SocketException('bağlantı yok');
    final client = open();
    final response = await client.get(url);

    expect(jsonDecode(response.body), {'baslik': 'Şampiyon Erzurumspor'});
    expect(response.headers['x-wp-totalpages'], '7');
    expect(OfflineHttpClient.isFromDisk(response), isTrue);
    expect(client.isOffline.value, isTrue);
  });

  test('internet varken ağdaki güncel yanıtı verir', () async {
    network = () async => json({'surum': 1});
    await open().get(url);
    await waitForWrite();

    network = () async => json({'surum': 2});
    final client = open();
    final response = await client.get(url);

    expect(jsonDecode(response.body), {'surum': 2});
    expect(OfflineHttpClient.isFromDisk(response), isFalse);
    expect(client.isOffline.value, isFalse);
  });

  test('istek sınırında (429) son kaydı verir ama çevrimdışı saymaz', () async {
    network = () async => json({'surum': 1});
    await open().get(url);
    await waitForWrite();

    network = () async => http.Response('<html>Too many requests</html>', 429);
    final client = open();

    expect(jsonDecode((await client.get(url)).body), {'surum': 1});
    expect(client.isOffline.value, isFalse);
  });

  test('yeterince yeni kayıt varsa ağa hiç gitmez, eskiyse yeniden ister', () async {
    network = () async => json({'surum': 1});
    await open().get(url);
    await waitForWrite();

    network = () async => json({'surum': 2});
    final headers = OfflineHttpClient.reuseFor(const Duration(hours: 6));
    OfflineHttpClient after(Duration elapsed) => OfflineHttpClient(
      store: store,
      inner: MockClient((_) => network()),
      now: () => DateTime.now().add(elapsed),
    );

    final fresh = await after(const Duration(hours: 1)).get(url, headers: headers);
    expect(jsonDecode(fresh.body), {'surum': 1});
    expect(OfflineHttpClient.isFromDisk(fresh), isFalse);

    final old = await after(const Duration(hours: 7)).get(url, headers: headers);
    expect(jsonDecode(old.body), {'surum': 2});
  });

  test('kayıt yoksa ağ hatası olduğu gibi iletilir', () async {
    network = () async => throw const SocketException('bağlantı yok');
    await expectLater(open().get(url), throwsA(isA<Exception>()));
  });

  test('hata yanıtları ve JSON olmayan içerik kaydedilmez', () async {
    network = () async => json({'hata': true}, status: 404);
    await open().get(url);
    network = () async => http.Response('<html></html>', 200);
    await open().get(url);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(directory.listSync(), isEmpty);
  });

  test('dosya sınırı aşılınca en eski kayıt silinir', () async {
    final small = DiskStore(() async => directory, maxFiles: 2);
    for (final name in ['a', 'b', 'c']) {
      await small.write(name, [1]);
      final age = Duration(minutes: 3 - ['a', 'b', 'c'].indexOf(name));
      final file = File('${directory.path}/$name');
      if (file.existsSync()) file.setLastModifiedSync(DateTime.now().subtract(age));
    }

    expect(await small.read('a'), isNull);
    expect(await small.read('c'), [1]);
  });

  test('sonuç arşivi uygulama yeniden açılınca korunur', () async {
    await ResultsArchive(store: store).addAll([
      {'idEvent': '1', 'strEvent': 'Erzurumspor vs Antalyaspor'},
    ]);

    expect((await ResultsArchive(store: store).all()).single['idEvent'], '1');
  });
}
