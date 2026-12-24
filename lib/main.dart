import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/wordpress_club_repository.dart';
import 'data/repositories/wordpress_news_repository.dart';
import 'data/repositories/firebase_squad_repository.dart';
import 'data/repositories/match_repository.dart';
import 'data/repositories/standings_repository.dart';
import 'data/repositories/static_shop_repository.dart';
import 'domain/repositories/repositories.dart';
import 'firebase_options.dart';
import 'presentation/pages/main_shell.dart';
import 'presentation/pages/splash/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.navy,
    ),
  );

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Bağımlılıklar uygulama ömrü boyunca bir kez oluşturulur (DI paketi yok).
  runApp(
    ErzurumsporfkApp(
      newsRepository: WordPressNewsRepository(),
      matchRepository: MatchRepository(),
      squadRepository: FirebaseSquadRepository(),
      shopRepository: StaticShopRepository(),
      standingsRepository: StandingsRepository(),
      clubRepository: WordPressClubRepository(),
    ),
  );
}

class ErzurumsporfkApp extends StatelessWidget {
  final INewsRepository newsRepository;
  final IMatchRepository matchRepository;
  final ISquadRepository squadRepository;
  final IShopRepository shopRepository;
  final IStandingsRepository standingsRepository;
  final IClubRepository clubRepository;

  const ErzurumsporfkApp({
    super.key,
    required this.newsRepository,
    required this.matchRepository,
    required this.squadRepository,
    required this.shopRepository,
    required this.standingsRepository,
    required this.clubRepository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: SplashPage(
        child: MainShell(
          newsRepository: newsRepository,
          matchRepository: matchRepository,
          squadRepository: squadRepository,
          shopRepository: shopRepository,
          standingsRepository: standingsRepository,
          clubRepository: clubRepository,
        ),
      ),
    );
  }
}
