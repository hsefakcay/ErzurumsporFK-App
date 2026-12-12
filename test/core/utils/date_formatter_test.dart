import 'package:erzurumsporfk/core/utils/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateFormatter.longDate', () {
    test('Türkçe ay adıyla biçimlendirir', () {
      expect(DateFormatter.longDate(DateTime(2026, 4, 19)), '19 Nisan 2026');
    });

    test('yılın ilk ve son ayını doğru gösterir', () {
      expect(DateFormatter.longDate(DateTime(2027, 1, 1)), '1 Ocak 2027');
      expect(DateFormatter.longDate(DateTime(2026, 12, 31)), '31 Aralık 2026');
    });
  });
}
