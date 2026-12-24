import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Dış bağlantıları (web, tel:, mailto:) cihazın kendi uygulamasında açar.
///
/// `canLaunchUrl` bilerek kullanılmaz: Android 11+ sürümlerinde manifest'te sorgu izni
/// yoksa `false` döner ve buton sessizce çalışmaz. Bunun yerine doğrudan açmayı dener,
/// başarısız olursa kullanıcıya bildirim gösterir.
abstract final class ExternalLink {
  static Future<void> open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (e) {
      debugPrint('ExternalLink ($url) hata: $e');
    }
    if (!opened) {
      messenger?.showSnackBar(const SnackBar(content: Text('Bağlantı açılamadı.')));
    }
  }
}
