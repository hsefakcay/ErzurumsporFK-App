import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/models/news_article.dart';
import '../../utils/external_link.dart';
import '../../widgets/common_widgets.dart';
import 'widgets/news_detail_image.dart';

/// Haber detay sayfası: görsel, kategori, başlık, tarih, içerik ve paylaş butonu.
/// Haber listeden geldiği için ek veri çekmez.
class NewsDetailPage extends StatelessWidget {
  final NewsArticle article;

  /// Listedeki görselle aynı Hero etiketi; aynı haber hem banner'da hem listede olabilir.
  final String heroTag;

  const NewsDetailPage({super.key, required this.article, required this.heroTag});

  static final ButtonStyle _overlayButtonStyle = IconButton.styleFrom(
    backgroundColor: AppColors.blackOverlay60,
    foregroundColor: AppColors.onSurface,
  );

  /// Listeyle tutarlı olsun diye listede de gösterilen tarih metni (`timeAgo`) önceliklidir;
  /// boşsa `publishedAt` biçimlendirilir.
  @visibleForTesting
  static String dateLabel(NewsArticle article) {
    if (article.timeAgo.isNotEmpty) return article.timeAgo;
    final date = article.publishedAt;
    return date != null ? DateFormatter.longDate(date) : '';
  }

  Future<void> _share(BuildContext context) async {
    final box = context.findRenderObject() as RenderBox?;
    await SharePlus.instance.share(
      ShareParams(
        subject: article.title,
        text: shareText(article),
        // iPad'de paylaşım menüsünün konumu için gerekli.
        sharePositionOrigin: box != null ? box.localToGlobal(Offset.zero) & box.size : null,
      ),
    );
  }

  /// Paylaşılan metin: başlık, kısa özet, kaynak linki ve uygulama adı.
  @visibleForTesting
  static String shareText(NewsArticle article) {
    final content = article.content?.trim() ?? '';
    final summary = content.length > 200 ? '${content.substring(0, 200).trimRight()}…' : content;
    return [
      article.title,
      if (summary.isNotEmpty) summary,
      if (article.sourceUrl case final url? when url.isNotEmpty) url,
      '— ${AppConstants.appName} ${AppConstants.conceptLabel.toLowerCase()}',
    ].join('\n\n');
  }

  @override
  Widget build(BuildContext context) {
    final paragraphs = (article.content ?? '')
        .split('\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            backgroundColor: AppColors.surface,
            // Parlak görsellerde de seçilebilsin diye ikonlar koyu zemin üzerinde.
            leading: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: IconButton(
                tooltip: 'Geri',
                style: _overlayButtonStyle,
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.of(context).maybePop(),
              ),
            ),
            actions: [
              Builder(
                builder: (buttonContext) => IconButton(
                  tooltip: 'Paylaş',
                  style: _overlayButtonStyle,
                  icon: const Icon(Icons.share_outlined),
                  onPressed: () => _share(buttonContext),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: NewsDetailImage(imageUrl: article.imageUrl, heroTag: heroTag),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(AppSpacing.md),
            sliver: SliverList.list(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: PositionChip(label: article.category),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(article.title, style: AppTextStyles.headlineLg),
                const SizedBox(height: AppSpacing.sm),
                if (dateLabel(article).isNotEmpty)
                  Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 14, color: AppColors.onSurfaceVariant),
                      const SizedBox(width: AppSpacing.xs),
                      Text(dateLabel(article), style: AppTextStyles.labelSm),
                    ],
                  ),
                const SizedBox(height: AppSpacing.md),
                Divider(color: AppColors.outlineVariant.withValues(alpha: 0.5)),
                const SizedBox(height: AppSpacing.md),
                if (paragraphs.isEmpty)
                  Text(
                    article.sourceUrl != null
                        ? 'Bu haberin fotoğrafları ve ayrıntıları kulüp sitesinde.'
                        : 'Bu haber için ayrıntılı içerik bulunmuyor.',
                    style: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
                  )
                else
                  for (final paragraph in paragraphs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Text(paragraph, style: AppTextStyles.bodyLg.copyWith(height: 1.6)),
                    ),
                if (article.sourceUrl case final url? when url.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: () => ExternalLink.open(context, url),
                    icon: const Icon(Icons.open_in_new, size: 18),
                    // Galeri haberlerinde fotoğraflar yalnızca kulüp sitesinde.
                    label: const Text('Kulüp sitesinde görüntüle'),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
