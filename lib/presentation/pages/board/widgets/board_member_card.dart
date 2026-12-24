import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/models/board_member.dart';

/// Yönetim kurulu üyesi kartı: fotoğraf, isim ve görev.
/// [highlighted] başkan kartı için altın çerçeve ve daha büyük fotoğraf kullanır.
class BoardMemberCard extends StatelessWidget {
  final BoardMember member;
  final bool highlighted;

  const BoardMemberCard({super.key, required this.member, this.highlighted = false});

  @override
  Widget build(BuildContext context) {
    final photoSize = highlighted ? 140.0 : 88.0;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.xxl),
        border: Border.all(
          color: highlighted
              ? AppColors.primary.withValues(alpha: 0.6)
              : AppColors.outline.withValues(alpha: 0.15),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: photoSize,
            height: photoSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: highlighted ? AppColors.primary : AppColors.outlineVariant,
                width: 2,
              ),
            ),
            child: ClipOval(
              child: CachedNetworkImage(
                imageUrl: member.imageUrl,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                placeholder: (_, _) => Container(color: AppColors.surfaceContainerHigh),
                errorWidget: (_, _, _) => Container(
                  color: AppColors.surfaceContainerHigh,
                  child: const Icon(Icons.person, color: AppColors.outline, size: 40),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            member.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (highlighted ? AppTextStyles.headlineMd : AppTextStyles.bodySm).copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            member.role,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSm.copyWith(
              color: AppColors.primary,
              fontSize: highlighted ? 13 : 10,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
