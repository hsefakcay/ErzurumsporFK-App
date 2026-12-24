import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../domain/models/news_article.dart';
import '../../../widgets/common_widgets.dart';

/// Yatay kaydırılan kategori filtresi. `null` seçim "Tümü" demektir.
class NewsCategoryBar extends StatelessWidget {
  final String? selected;
  final ValueChanged<String?> onSelected;

  const NewsCategoryBar({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    const options = <String?>[null, ...NewsArticle.categories];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, index) {
          final category = options[index];
          return Center(
            child: CategoryChip(
              label: category ?? 'Tümü',
              isSelected: category == selected,
              onTap: () => onSelected(category),
            ),
          );
        },
      ),
    );
  }
}
