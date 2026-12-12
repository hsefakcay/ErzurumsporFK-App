import '../../core/utils/html_text.dart';
import '../../core/utils/turkish_text.dart';

/// Yönetim kurulu üyesi.
class BoardMember {
  final String name;
  final String role;
  final String imageUrl;

  const BoardMember({required this.name, required this.role, required this.imageUrl});

  /// Görevler sitedeki gibi büyük harflidir ("AS BAŞKAN, MALİ İŞLER"); "STK" gibi
  /// kısaltmalar bozulmasın diye dönüştürülmez.
  bool get isPresident => role == 'BAŞKAN';

  static final RegExp _photo = RegExp(r'url\(([^)]+)\)');
  static final RegExp _names = RegExp(r'tmm_names">(.*?)</div>', dotAll: true);
  static final RegExp _job = RegExp(r'tmm_job">(.*?)</div>', dotAll: true);

  /// Kulüp sitesindeki "Yönetim" sayfasının HTML'inden üyeleri sırasıyla çıkarır.
  /// Sayfa "Team Members" eklentisiyle oluşturuluyor: her üye bir `tmm_member` bloğu.
  static List<BoardMember> listFromWordPressHtml(String html) {
    return html
        .split('class="tmm_member"')
        .skip(1)
        .map((block) {
          final name = _text(_names.firstMatch(block)?.group(1));
          final role = _text(_job.firstMatch(block)?.group(1));
          final photo = _photo.firstMatch(block)?.group(1)?.replaceAll(RegExp('[\'"]'), '') ?? '';
          return BoardMember(
            name: TurkishText.titleCase(name),
            role: TurkishText.toUpper(role),
            imageUrl: photo.startsWith('https://') ? photo : '',
          );
        })
        .where((member) => member.name.isNotEmpty)
        .toList();
  }

  static String _text(String? html) =>
      html == null ? '' : HtmlText.decodeEntities(html.replaceAll(RegExp('<[^>]+>'), ' ')).trim();
}
