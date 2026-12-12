import 'package:erzurumsporfk/data/repositories/firebase_squad_repository.dart';
import 'package:erzurumsporfk/domain/models/player.dart';
import 'package:erzurumsporfk/domain/models/staff_member.dart';
import 'package:flutter_test/flutter_test.dart';

Player _player(String name, int number, {String position = ''}) => Player(
  id: name,
  name: name,
  position: position,
  nationality: '',
  jerseyNumber: number,
  imageUrl: '',
);

StaffMember _staff(String name, int order) =>
    StaffMember(id: name, name: name, role: '', imageUrl: '', order: order);

void main() {
  group('FirebaseSquadRepository.sortPlayers', () {
    test('önce kalecileri, sonra forma numarasına göre sıralar', () {
      final sorted = FirebaseSquadRepository.sortPlayers([
        _player('Owusu', 42),
        _player('Anapa', 17, position: Player.goalkeeper),
        _player('Ebosele', 2),
        _player('Taşkıran', 1, position: Player.goalkeeper),
      ]);

      expect(sorted.map((p) => p.name), ['Taşkıran', 'Anapa', 'Ebosele', 'Owusu']);
    });
  });

  group('FirebaseSquadRepository.sortStaff', () {
    test('sitedeki sıraya, eşitse isme göre sıralar', () {
      final sorted = FirebaseSquadRepository.sortStaff([
        _staff('Kula', 6),
        _staff('Özbalta', 0),
        _staff('Akçeken', 1),
        _staff('Erbay', 1),
      ]);

      expect(sorted.map((s) => s.name), ['Özbalta', 'Akçeken', 'Erbay', 'Kula']);
    });
  });
}
