import 'dart:convert';
import 'dart:io';

import 'package:erzurumsporfk/domain/models/player.dart';
import 'package:erzurumsporfk/domain/models/staff_member.dart';
import 'package:flutter_test/flutter_test.dart';

/// `tool/firestore/squad.json` Firestore'a yazılmadan önce tutarlı olmalı;
/// hatalı bir düzenleme `sync_squad.mjs --apply` ile canlı veriye gitmesin.
void main() {
  final json =
      jsonDecode(File('tool/firestore/squad.json').readAsStringSync()) as Map<String, dynamic>;
  final players = (json['players'] as List).cast<Map<String, dynamic>>();
  final staffs = (json['staffs'] as List).cast<Map<String, dynamic>>();

  test('belge kimlikleri tekrarsız ve URL güvenli', () {
    final ids = [...players, ...staffs].map((item) => item['id'] as String).toList();
    expect(ids.toSet(), hasLength(ids.length));
    for (final id in ids) {
      expect(id, matches(RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$')), reason: id);
    }
  });

  test('oyuncular uygulama modeline okunabiliyor', () {
    final parsed = players.map((p) => Player.fromJson(p, p['id'] as String)).toList();

    expect(parsed, isNotEmpty);
    expect(parsed.map((p) => p.jerseyNumber).toSet(), hasLength(parsed.length));
    expect(parsed.where((p) => p.isGoalkeeper), isNotEmpty);
    for (final player in parsed) {
      expect(player.jerseyNumber, greaterThan(0), reason: player.name);
      expect(player.imageUrl, startsWith('https://'), reason: player.name);
      expect(player.position, anyOf('', Player.goalkeeper), reason: player.name);
    }
  });

  test('teknik kadroda tek bir teknik direktör var', () {
    final parsed = staffs.map((s) => StaffMember.fromJson(s, s['id'] as String)).toList();
    final technical = parsed.where((s) => !s.isSupportStaff);

    expect(technical.where((s) => s.role == 'Teknik Direktör'), hasLength(1));
    expect(parsed.where((s) => s.isSupportStaff), isNotEmpty);
    for (final staff in parsed) {
      expect(staff.imageUrl, startsWith('https://'), reason: staff.name);
    }
  });
}
