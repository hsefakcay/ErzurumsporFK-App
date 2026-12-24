import 'package:material_ui/material_ui.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

/// Hakkımızda sayfası: kulüp tanıtımı ve uygulamanın konsept olduğuna dair bilgi.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Hakkımızda', style: AppTextStyles.headlineMd), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.outline.withValues(alpha: 0.1)),
              ),
              child: Column(
                children: [
                  Image.asset(AppAssets.logoPath, width: MediaQuery.of(context).size.width * 0.3),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    "Sporun başkenti olan Erzurum’da 24 Mart 1972 yılında kurulan Erzurum Büyükşehir Belediyespor, Erzurum Büyükşehir Belediye Başkanı Mehmet Sekmen tarafından ismi Büyükşehir Belediye Erzurumspor olarak değiştirilmiştir. Amatör ruhtan profesyonelliğe Başkan Mehmet Sekmen ile ulaşan takımımız, 3 yıl gibi kısa bir sürede 3. Lig'den Süper Lig'e yükselmiştir. Mavi Beyazlı kulübümüz Türkiye'de en büyük taraftar kitlesine sahip Anadolu takımlarından biridir.",
                    style: AppTextStyles.bodySm,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _ConceptNotice(),
          ],
        ),
      ),
    );
  }
}

/// Uygulamanın kulüple resmi bağı olmadığını belirten bilgi kutusu.
class _ConceptNotice extends StatelessWidget {
  const _ConceptNotice();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.primary, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              '${AppConstants.conceptLabel}. Bu uygulama bir taraftar tarafından geliştirilmiştir; '
              'Erzurumspor FK ile resmi bir bağı yoktur.',
              style: AppTextStyles.bodySm.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
