import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../domain/models/product.dart';

/// Mağaza görseli. Ürün fotoğrafları beyaz zeminli olduğu için açık zemin
/// üzerinde, kırpılmadan (contain) gösterilir.
class ProductImage extends StatelessWidget {
  final Product product;
  final EdgeInsets padding;

  const ProductImage({super.key, required this.product, this.padding = EdgeInsets.zero});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.productBackground,
      child: Padding(
        padding: padding,
        child: CachedNetworkImage(
          imageUrl: product.imageUrl,
          fit: BoxFit.contain,
          placeholder: (_, _) => const Center(
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.outline),
          ),
          errorWidget: (_, _, _) =>
              const Icon(Icons.image_not_supported_outlined, color: AppColors.outline),
        ),
      ),
    );
  }
}
