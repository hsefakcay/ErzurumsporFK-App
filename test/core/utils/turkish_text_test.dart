import 'package:erzurumsporfk/core/utils/turkish_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('I/ı ve İ/i harflerini Türkçe kurallarla dönüştürür', () {
    expect(TurkishText.toLower('IŞIK İNCİ'), 'ışık inci');
    expect(TurkishText.toUpper('ışık inci'), 'IŞIK İNCİ');
  });

  test('titleCase her kelimenin ilk harfini büyütür', () {
    expect(TurkishText.titleCase('VEYSİ AYHAN'), 'Veysi Ayhan');
    expect(TurkishText.titleCase('ÇETİN  GÖZÜTOK '), 'Çetin Gözütok');
    expect(TurkishText.titleCase('AKIN ALTUNIŞIK'), 'Akın Altunışık');
    expect(TurkishText.titleCase('ibrahim'), 'İbrahim');
  });
}
