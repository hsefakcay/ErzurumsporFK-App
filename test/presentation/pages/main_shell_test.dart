import 'package:erzurumsporfk/data/repositories/mock_match_repository.dart';
import 'package:erzurumsporfk/data/repositories/mock_squad_repository.dart';
import 'package:erzurumsporfk/data/repositories/static_shop_repository.dart';
import 'package:erzurumsporfk/domain/models/news_article.dart';
import 'package:erzurumsporfk/domain/repositories/repositories.dart';
import 'package:erzurumsporfk/presentation/pages/main_shell.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class _EmptyNewsRepository implements INewsRepository {
  @override
  Future<NewsArticle?> getFeaturedNews() async => null;
  @override
  Future<List<NewsArticle>> getLatestNews() async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Testte açılmayan sayfaların repository'leri.
class _UnusedStandingsRepository implements IStandingsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _UnusedClubRepository implements IClubRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('menü açıkken geri tuşu uygulamadan çıkmaz, menüyü kapatır', (tester) async {
    final handlesBack = <bool>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
        handlesBack.add(call.arguments as bool);
      }
      return null;
    });
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    await tester.pumpWidget(
      MaterialApp(
        home: MainShell(
          newsRepository: _EmptyNewsRepository(),
          matchRepository: MockMatchRepository(),
          squadRepository: MockSquadRepository(),
          shopRepository: StaticShopRepository(),
          standingsRepository: _UnusedStandingsRepository(),
          clubRepository: _UnusedClubRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.text('Hakkımızda'), findsOneWidget);
    expect(handlesBack.last, isTrue, reason: 'Android geri tuşunu uygulamaya iletmeli');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Hakkımızda'), findsNothing);
    expect(handlesBack.last, isFalse, reason: 'Menü kapalıyken geri tuşu uygulamadan çıkar');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
