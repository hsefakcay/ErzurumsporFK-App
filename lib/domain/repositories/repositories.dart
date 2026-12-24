import '../models/board_member.dart';
import '../models/facility.dart';
import '../models/news_article.dart';
import '../models/news_page.dart';
import '../models/match.dart';
import '../models/match_results.dart';
import '../models/player.dart';
import '../models/staff_member.dart';
import '../models/product.dart';
import '../models/standing.dart';
import '../models/league_info.dart';

/// OCP & DIP: Repository arayüzü - soyutlama.
/// Tüm veri kaynakları bu arayüzü implemente eder.
abstract interface class INewsRepository {
  Future<List<NewsArticle>> getLatestNews();
  Future<NewsArticle?> getFeaturedNews();

  /// Haberleri sayfa sayfa getirir ([page] 1'den başlar). [category] verilirse
  /// yalnızca o kategori (bkz. `NewsArticle.categories`). Ağ hatasında hata fırlatır;
  /// ekran "Tekrar dene" gösterebilsin diye boş liste dönülmez.
  Future<NewsPage> getNewsPage({int page = 1, String? category});
}

abstract interface class IMatchRepository {
  Future<Match?> getNextMatch();
  Future<List<Match>> getUpcomingMatches();
  Future<List<Match>> getLastMatches();

  /// Bu sezon oynanmış maçlar. En yeni [roundCount] lig haftasını ve o döneme denk
  /// gelen kupa maçlarını kapsar; daha eskisi için sayı artırılarak yeniden çağrılır.
  Future<MatchResults> getResults({required int roundCount});

  /// Erzurumspor'un mevcut lig ve sezon bilgisini döndürür.
  Future<LeagueInfo?> getLeagueInfo();
}

abstract interface class ISquadRepository {
  Future<List<Player>> getPlayers();
  Future<List<StaffMember>> getTechnicalStaff();
  Future<List<StaffMember>> getSupportStaff();
}

abstract interface class IShopRepository {
  List<Product> getProducts();
  Product? getFeaturedProduct();
  String getStoreUrl();
}

abstract interface class IStandingsRepository {
  /// Puan durumunu getirir.
  /// [leagueId] ve [season] verilirse dinamik olarak o lig/sezon için çeker.
  /// Verilmezse varsayılan değerler kullanılır.
  Future<List<Standing>> getStandings({String? leagueId, String? season});
}

/// Kulübün kurumsal bilgileri: yönetim kurulu ve tesisler.
abstract interface class IClubRepository {
  Future<List<BoardMember>> getBoardMembers();
  Future<List<Facility>> getFacilities();
}
