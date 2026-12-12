/// Türkçe tarih biçimlendirme yardımcıları (intl paketi olmadan).
abstract final class DateFormatter {
  static const List<String> _months = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  static const List<String> _weekdays = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  /// "19 Nisan 2026"
  static String longDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';

  /// "12 Aralık Cumartesi"
  static String dayWithWeekday(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${_weekdays[date.weekday - 1]}';

  /// "12 Aralık Cumartesi, 13:30"
  static String dayWithTime(DateTime date) => '${dayWithWeekday(date)}, ${time(date)}';

  /// "13:30"
  static String time(DateTime date) =>
      '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
