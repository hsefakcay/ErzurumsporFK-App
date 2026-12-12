import '../../core/utils/html_text.dart';

/// Kulüp tesisi: başlık, açıklama ve fotoğraflar.
class Facility {
  final String title;
  final String description;
  final List<String> imageUrls;

  const Facility({required this.title, required this.description, required this.imageUrls});

  bool get isEmpty => description.isEmpty && imageUrls.isEmpty;

  static final RegExp _headings = RegExp(r'<h[1-6][^>]*>.*?</h[1-6]>', dotAll: true);

  /// Kulüp sitesindeki bir tesis sayfasının HTML'inden oluşturur.
  /// Sayfa başlıkları ([title] ile aynı bilgi) açıklamaya alınmaz.
  factory Facility.fromWordPressHtml(String html, {required String title}) {
    return Facility(
      title: title,
      description: HtmlText.toPlainText(html.replaceAll(_headings, '')),
      imageUrls: HtmlText.imageUrls(html),
    );
  }
}
