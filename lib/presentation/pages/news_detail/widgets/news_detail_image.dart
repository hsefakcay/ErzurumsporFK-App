import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Haber detayının üst görseli; alt kısmı içerikle birleşsin diye gradient içerir.
class NewsDetailImage extends StatelessWidget {
  final String imageUrl;
  final String heroTag;

  const NewsDetailImage({super.key, required this.imageUrl, required this.heroTag});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Hero(
          tag: heroTag,
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: (_, _) => Container(color: AppColors.surfaceContainer),
            errorWidget: (_, _, _) => Container(
              color: AppColors.surfaceContainer,
              child: const Icon(Icons.image_not_supported_outlined, color: AppColors.outline),
            ),
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.blackOverlay40, Colors.transparent, AppColors.surface],
              stops: [0, 0.4, 1],
            ),
          ),
        ),
      ],
    );
  }
}
