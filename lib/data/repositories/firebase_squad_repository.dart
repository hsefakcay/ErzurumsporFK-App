import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../domain/models/player.dart';
import '../../domain/models/staff_member.dart';
import '../../domain/repositories/repositories.dart';

/// Kadroyu Firestore `teams/erzurumspor/{players,staffs}` koleksiyonlarından okur.
/// Veri `tool/firestore/sync_squad.mjs` ile kulüp sitesindeki kadroyla eşitlenir.
class FirebaseSquadRepository implements ISquadRepository {
  final FirebaseFirestore _firestore;

  FirebaseSquadRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _team =>
      _firestore.collection('teams').doc('erzurumspor');

  @override
  Future<List<Player>> getPlayers() async {
    try {
      final snapshot = await _get(_team.collection('players'));
      return sortPlayers(snapshot.docs.map((doc) => Player.fromJson(doc.data(), doc.id)));
    } catch (e) {
      debugPrint('FirebaseSquadRepository (getPlayers) hata: $e');
      return [];
    }
  }

  @override
  Future<List<StaffMember>> getTechnicalStaff() => _staff(isSupportStaff: false);

  @override
  Future<List<StaffMember>> getSupportStaff() => _staff(isSupportStaff: true);

  Future<List<StaffMember>> _staff({required bool isSupportStaff}) async {
    try {
      final snapshot = await _get(
        _team.collection('staffs').where('isSupportStaff', isEqualTo: isSupportStaff),
      );
      return sortStaff(snapshot.docs.map((doc) => StaffMember.fromJson(doc.data(), doc.id)));
    } catch (e) {
      debugPrint('FirebaseSquadRepository (staff) hata: $e');
      return [];
    }
  }

  /// Firestore son okunan kadroyu telefonda saklar. İnternet yokken sunucuyu uzun
  /// süre beklememek için [_serverTimeout] sonunda o kayıt kullanılır.
  static const Duration _serverTimeout = Duration(seconds: 5);

  Future<QuerySnapshot<Map<String, dynamic>>> _get(Query<Map<String, dynamic>> query) {
    final fromServer = query.get();
    return fromServer.timeout(
      _serverTimeout,
      onTimeout: () async {
        final saved = await query.get(const GetOptions(source: Source.cache));
        // Kayıt yoksa (ilk açılış, yavaş internet) sunucuyu beklemeye devam et.
        return saved.docs.isNotEmpty ? saved : fromServer;
      },
    );
  }

  /// Kulüp sitesindeki gibi: önce kaleciler, sonra forma numarasına göre.
  @visibleForTesting
  static List<Player> sortPlayers(Iterable<Player> players) {
    return players.toList()..sort((a, b) {
      if (a.isGoalkeeper != b.isGoalkeeper) return a.isGoalkeeper ? -1 : 1;
      return a.jerseyNumber.compareTo(b.jerseyNumber);
    });
  }

  /// Kulüp sitesindeki sıra (`order`); eşitse isim sırası.
  @visibleForTesting
  static List<StaffMember> sortStaff(Iterable<StaffMember> staff) {
    return staff.toList()..sort((a, b) {
      final byOrder = a.order.compareTo(b.order);
      return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
    });
  }
}
