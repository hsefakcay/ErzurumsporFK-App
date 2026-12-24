import 'package:erzurumsporfk/domain/models/board_member.dart';
import 'package:erzurumsporfk/domain/models/facility.dart';
import 'package:erzurumsporfk/domain/repositories/repositories.dart';
import 'package:erzurumsporfk/presentation/pages/board/board_page.dart';
import 'package:erzurumsporfk/presentation/pages/facilities/facilities_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _FakeClubRepository implements IClubRepository {
  List<BoardMember> members;
  List<Facility> facilities;
  int boardCalls = 0;

  _FakeClubRepository({this.members = const [], this.facilities = const []});

  @override
  Future<List<BoardMember>> getBoardMembers() async {
    boardCalls++;
    return members;
  }

  @override
  Future<List<Facility>> getFacilities() async => facilities;
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Future<void> pump(WidgetTester tester, Widget page) async {
    await tester.pumpWidget(MaterialApp(home: page));
    await tester.pumpAndSettle();
  }

  group('BoardPage', () {
    testWidgets('başkanı ve diğer üyeleri gösterir', (tester) async {
      final repository = _FakeClubRepository(
        members: const [
          BoardMember(name: 'Ahmet Dal', role: 'BAŞKAN', imageUrl: ''),
          BoardMember(name: 'Veysi Ayhan', role: 'BAŞKAN VEKİLİ', imageUrl: ''),
        ],
      );
      await pump(tester, BoardPage(clubRepository: repository));

      expect(find.text('Ahmet Dal'), findsOneWidget);
      expect(find.text('BAŞKAN'), findsOneWidget);
      expect(find.text('Veysi Ayhan'), findsOneWidget);
    });

    testWidgets('veri yoksa mesaj ve "Tekrar dene" gösterir, butonla yeniden ister', (
      tester,
    ) async {
      final repository = _FakeClubRepository();
      await pump(tester, BoardPage(clubRepository: repository));

      expect(find.text('Yönetim kurulu bilgisi şu an alınamadı.'), findsOneWidget);

      repository.members = const [BoardMember(name: 'Ahmet Dal', role: 'BAŞKAN', imageUrl: '')];
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();

      expect(repository.boardCalls, 2);
      expect(find.text('Ahmet Dal'), findsOneWidget);
    });
  });

  group('FacilitiesPage', () {
    testWidgets('tesis başlıklarını ve açıklamasını gösterir', (tester) async {
      final repository = _FakeClubRepository(
        facilities: const [
          Facility(
            title: 'Yüksek İrtifa Kamp Merkezi',
            description: 'Toplam 11 saha bulunuyor.',
            imageUrls: [],
          ),
        ],
      );
      await pump(tester, FacilitiesPage(clubRepository: repository));

      expect(find.text('Yüksek İrtifa Kamp Merkezi'), findsOneWidget);
      expect(find.text('Toplam 11 saha bulunuyor.'), findsOneWidget);
    });

    testWidgets('veri yoksa mesaj gösterir', (tester) async {
      await pump(tester, FacilitiesPage(clubRepository: _FakeClubRepository()));
      expect(find.text('Tesis bilgisi şu an alınamadı.'), findsOneWidget);
    });
  });
}
