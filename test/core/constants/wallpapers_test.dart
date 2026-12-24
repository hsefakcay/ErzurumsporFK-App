import 'dart:io';

import 'package:erzurumsporfk/core/constants/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('listedeki duvar kağıtları klasördekilerle aynı', () {
    final files = Directory(
      'assets/images/wallpapers',
    ).listSync().map((file) => file.path).where((path) => !path.endsWith('.DS_Store'));

    // Klasörün tamamı uygulamaya girer; listede olmayan dosya boşuna yer kaplar.
    expect(files, unorderedEquals(AppAssets.wallpapers));
  });
}
