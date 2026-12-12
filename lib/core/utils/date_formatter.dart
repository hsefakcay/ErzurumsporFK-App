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

  /// "19 Nisan 2026"
  static String longDate(DateTime date) => '${date.day} ${_months[date.month - 1]} ${date.year}';
}
