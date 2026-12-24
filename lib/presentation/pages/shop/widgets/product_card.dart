import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/models/product.dart';
import '../../../utils/external_link.dart';
import '../../../widgets/common_widgets.dart';
import 'product_image.dart';

/// Ürün vitrin kartı: kenardan kenara afiş, ad ve "Hemen Al"; fiyat yok.
/// Kartın tamamı ürünün kulüp mağazasındaki sayfasını açar.
class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    void openProduct() => ExternalLink.open(context, product.productUrl);

    return Material(
      color: AppColors.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        side: BorderSide(color: AppColors.primary.withValues(alpha: 0.15)),
      ),
      child: InkWell(
        onTap: openProduct,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: ProductImage.posterAspectRatio,
              child: ProductImage(product: product),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.smd),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.smd,
                children: [
                  Text(
                    product.name,
                    style: AppTextStyles.bodySm.copyWith(fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  GoldButton(label: 'Hemen Al', icon: Icons.shopping_cart, onPressed: openProduct),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
