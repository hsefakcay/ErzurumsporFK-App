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

  test('dayWithTime gün adı ve saati ekler', () {
    expect(DateFormatter.dayWithTime(DateTime(2026, 12, 12, 13, 30)), '12 Aralık Cumartesi, 13:30');
    expect(DateFormatter.time(DateTime(2026, 1, 1, 9, 5)), '09:05');
    expect(DateFormatter.dayWithWeekday(DateTime(2027, 1, 17)), '17 Ocak Pazar');
  });
}
