import 'dart:io';

import 'package:flutter/foundation.dart';

/// Küçük dosyaları adıyla diskte saklar.
///
/// Diskteki bir sorun uygulamayı durdurmamalı: okuma hatası "kayıt yok" sayılır,
/// yazma hatası yalnızca loglanır.
class DiskStore {
  final Future<Directory> Function() _openDirectory;
  final int maxFiles;

  Future<Directory>? _directory;

  DiskStore(this._openDirectory, {this.maxFiles = 80});

  Future<Directory> _open() =>
      _directory ??= _openDirectory().then((d) => d.create(recursive: true));

  Future<Uint8List?> read(String name) async {
    try {
      final file = File('${(await _open()).path}/$name');
      return await file.exists() ? await file.readAsBytes() : null;
    } catch (e) {
      debugPrint('DiskStore okuma hatası ($name): $e');
      return null;
    }
  }

  Future<void> write(String name, List<int> bytes) async {
    try {
      final directory = await _open();
      // Önce geçici dosyaya yazılır; yarım kalan yazma eski kaydı bozmaz.
      final temp = File('${directory.path}/$name.${DateTime.now().microsecondsSinceEpoch}.tmp');
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename('${directory.path}/$name');
      await _removeOldest(directory);
    } catch (e) {
      debugPrint('DiskStore yazma hatası ($name): $e');
    }
  }

  /// Dosya sayısı [maxFiles] değerini aşınca en eski kayıtları siler.
  Future<void> _removeOldest(Directory directory) async {
    final files = await directory
        .list()
        .where((entry) => entry is File && !entry.path.endsWith('.tmp'))
        .cast<File>()
        .toList();
    if (files.length <= maxFiles) return;

    final dated = [for (final file in files) (file, await file.lastModified())]
      ..sort((a, b) => a.$2.compareTo(b.$2));
    for (final (file, _) in dated.take(files.length - maxFiles)) {
      await file.delete();
    }
  }
}
