import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Kaydırılabilir tesis fotoğrafları ve "3 / 19" sayacı.
class FacilityGallery extends StatefulWidget {
  final List<String> imageUrls;

  const FacilityGallery({super.key, required this.imageUrls});

  @override
  State<FacilityGallery> createState() => _FacilityGalleryState();
}

class _FacilityGalleryState extends State<FacilityGallery> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.xxl),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              itemCount: widget.imageUrls.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (_, index) => CachedNetworkImage(
                imageUrl: widget.imageUrls[index],
                fit: BoxFit.cover,
                placeholder: (_, _) => Container(color: AppColors.surfaceContainer),
                errorWidget: (_, _, _) => Container(
                  color: AppColors.surfaceContainer,
                  child: const Icon(Icons.image_not_supported_outlined, color: AppColors.outline),
                ),
              ),
            ),
            if (widget.imageUrls.length > 1)
              Positioned(
                right: AppSpacing.sm,
                bottom: AppSpacing.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.blackOverlay60,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: Text(
                    '${_index + 1} / ${widget.imageUrls.length}',
                    style: AppTextStyles.labelSm.copyWith(color: AppColors.onSurface),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
