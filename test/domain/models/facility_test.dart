import 'package:erzurumsporfk/domain/models/facility.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/club_site_fixtures.dart';

void main() {
  group('Facility.fromWordPressHtml', () {
    test('başlığı atlar, paragrafları ve HTTPS görseli alır', () {
      final facility = Facility.fromWordPressHtml(campCenterPageHtml, title: 'Kamp Merkezi');

      expect(facility.title, 'Kamp Merkezi');
      expect(
        facility.description,
        'Palandöken Dağı’nın eteklerinde kurulan kamp merkezi.\nToplam 11 saha bulunuyor.',
      );
      expect(facility.imageUrls, ['https://erzurumsporfk.org/a.jpg']);
    });

    test('galeri sayfasında fotoğrafları alır, açıklama boş kalır', () {
      final facility = Facility.fromWordPressHtml(clubFacilitiesPageHtml, title: 'Tesisler');

      expect(facility.description, isEmpty);
      expect(facility.imageUrls, [
        'https://erzurumsporfk.org/t-1.jpg',
        'https://erzurumsporfk.org/t-2.jpg',
      ]);
      expect(facility.isEmpty, isFalse);
    });

    test('metin ve görsel yoksa boş sayılır', () {
      expect(Facility.fromWordPressHtml('<h3>Başlık</h3>', title: 'x').isEmpty, isTrue);
    });
  });
}
