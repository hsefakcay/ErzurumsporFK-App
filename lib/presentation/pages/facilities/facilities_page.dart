import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/models/facility.dart';
import '../../../domain/repositories/repositories.dart';
import '../../widgets/state_views.dart';
import 'widgets/facility_gallery.dart';

/// Tesisler sayfası: kulüp tesisleri ve Yüksek İrtifa Kamp Merkezi.
/// Veri kulüp sitesindeki "Tesisler" sayfalarından gelir.
class FacilitiesPage extends StatefulWidget {
  final IClubRepository clubRepository;

  const FacilitiesPage({super.key, required this.clubRepository});

  @override
  State<FacilitiesPage> createState() => _FacilitiesPageState();
}

class _FacilitiesPageState extends State<FacilitiesPage> {
  late Future<List<Facility>> _facilitiesFuture = widget.clubRepository.getFacilities();

  void _reload() {
    setState(() {
      _facilitiesFuture = widget.clubRepository.getFacilities();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Tesisler', style: AppTextStyles.headlineMd), centerTitle: true),
      body: FutureBuilder<List<Facility>>(
        future: _facilitiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) return const LoadingView();

          final facilities = snapshot.data ?? const [];
          if (facilities.isEmpty) {
            return MessageView(
              icon: Icons.stadium_outlined,
              message: 'Tesis bilgisi şu an alınamadı.',
              onRetry: _reload,
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: facilities.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xl),
              itemBuilder: (_, index) => _FacilitySection(facility: facilities[index]),
            ),
          );
        },
      ),
    );
  }
}

class _FacilitySection extends StatelessWidget {
  final Facility facility;

  const _FacilitySection({required this.facility});

  @override
  Widget build(BuildContext context) {
    final paragraphs = facility.description.split('\n').where((p) => p.trim().isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.stadium_outlined, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(facility.title, style: AppTextStyles.headlineMd)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (facility.imageUrls.isNotEmpty) FacilityGallery(imageUrls: facility.imageUrls),
        for (final paragraph in paragraphs)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.md),
            child: Text(paragraph, style: AppTextStyles.bodyMd.copyWith(height: 1.6)),
          ),
      ],
    );
  }
}
