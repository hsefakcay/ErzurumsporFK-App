import 'package:erzurumsporfk/core/constants/app_constants.dart';
import 'package:erzurumsporfk/presentation/pages/wallpapers/wallpapers_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const wallpapers = AppAssets.wallpapers;

  /// Ekranın ortasındaki duvar kağıdının asset yolu.
  String shown(WidgetTester tester) =>
      (tester.widget<Image>(find.byType(Image).hitTestable()).image as AssetImage).assetName;

  Future<void> tapAt(WidgetTester tester, double x) async {
    await tester.tapAt(Offset(x, 300));
    await tester.pumpAndSettle();
  }

  testWidgets('sağa dokununca ilerler, sondan sonra başa döner', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WallpapersPage()));
    expect(shown(tester), wallpapers.first);

    for (final expected in [...wallpapers.skip(1), wallpapers.first]) {
      await tapAt(tester, 700);
      expect(shown(tester), expected);
    }
  });

  testWidgets('sola dokununca geri gider, baştan önce sona döner', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: WallpapersPage()));

    await tapAt(tester, 50);
    expect(shown(tester), wallpapers.last);
    await tapAt(tester, 50);
    expect(shown(tester), wallpapers[wallpapers.length - 2]);
  });
}
