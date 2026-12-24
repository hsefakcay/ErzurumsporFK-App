import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../domain/models/product.dart';

/// Mağaza görseli, bulunduğu alanı tamamen doldurur.
///
/// Mağazadaki görseller kare, ama asıl afiş ortada 3:4 oranında ve iki yanında
/// beyaz şerit var. [posterAspectRatio] oranındaki bir alanda bu şeritler
/// kırpılır, afişin kendisi eksiksiz görünür.
class ProductImage extends StatelessWidget {
  static const double posterAspectRatio = 3 / 4;

  final Product product;

  const ProductImage({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: product.imageUrl,
      fit: BoxFit.cover,
      placeholder: (_, _) =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.outline)),
      errorWidget: (_, _, _) =>
          const Icon(Icons.image_not_supported_outlined, color: AppColors.outline),
    );
  }
}
