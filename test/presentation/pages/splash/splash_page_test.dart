import 'package:erzurumsporfk/presentation/pages/splash/splash_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('ilk karede logo ekranın ortasında, sonunda uygulama açılır', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(const MaterialApp(home: SplashPage(child: Text('uygulama'))));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    });
    await tester.pump();

    // Native açılış ekranı logoyu tam ortada gösterir; geçişte kaymamalı.
    final screen = tester.getCenter(find.byType(SplashPage));
    final logo = find.byWidgetPredicate((w) => w is Image && w.width == 140);
    expect(tester.getCenter(logo), screen);
    expect(tester.getSize(logo), const Size(140, 140));

    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2600)));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    }

    expect(find.text('uygulama'), findsOneWidget);
    expect(find.text('ERZURUMSPOR'), findsNothing);
  });
}
