import 'package:erzurumsporfk/domain/models/board_member.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fixtures/club_site_fixtures.dart';

void main() {
  group('BoardMember.listFromWordPressHtml', () {
    final members = BoardMember.listFromWordPressHtml(boardPageHtml);

    test('üyeleri sitedeki sırayla çıkarır', () {
      expect(members.map((m) => m.name), ['Ahmet Dal', 'Veysi Ayhan', 'Yavuz Tahtacı']);
    });

    test('görevleri kısaltmalar bozulmadan büyük harfli bırakır', () {
      expect(members[2].role, 'STK, DERNEKLER VE TEMSİLCİLİKLER SORUMLUSU');
    });

    test('başkanı tanır', () {
      expect(members.where((m) => m.isPresident).map((m) => m.name), ['Ahmet Dal']);
    });

    test('yalnızca HTTPS fotoğrafları kabul eder', () {
      expect(members[0].imageUrl, 'https://erzurumsporfk.org/wp-content/uploads/uye.jpg');
      expect(members[2].imageUrl, isEmpty);
    });

    test('üye bloğu yoksa boş liste döner', () {
      expect(BoardMember.listFromWordPressHtml('<p>Bakımda</p>'), isEmpty);
    });
  });
}
