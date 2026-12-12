/// Türkçe'ye özgü büyük/küçük harf dönüşümleri (I/ı ve İ/i).
/// Dart'ın `toLowerCase` / `toUpperCase` metotları dile duyarlı değildir.
abstract final class TurkishText {
  static String toLower(String input) =>
      input.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

  static String toUpper(String input) =>
      input.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();

  /// "VEYSİ AYHAN" → "Veysi Ayhan", "ÇETİN GÖZÜTOK" → "Çetin Gözütok".
  static String titleCase(String input) {
    return input
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) {
          final lower = toLower(word);
          return toUpper(lower.substring(0, 1)) + lower.substring(1);
        })
        .join(' ');
  }
}
